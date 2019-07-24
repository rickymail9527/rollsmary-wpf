using CRM.Data.Infos.Other;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Other;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Other;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "OtherService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select OtherService.svc or OtherService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class OtherService : IOtherService {

        #region Casino
        public GetCasinoCardRp GetCasinoCard(GetCasinoCardRt pRt) {
            GetCasinoCardRp _rp = new GetCasinoCardRp();
            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetCasinoCard(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetCasinoCardRp SetCasinoCard(SetCasinoCardRt pRt, ActionType type) {
            SetCasinoCardRp _rp = new SetCasinoCardRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetCasinoCard(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion

        #region 戶口跟進組別管理

        public GetAgentFollowUpRp GetAgentFollowUp(GetAgentFollowUpRt pRt) {
            GetAgentFollowUpRp _rp = new GetAgentFollowUpRp();
            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAgentFollowUp(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentFollowUpDtlRp GetAgentFollowUpDtl(GetAgentFollowUpDtlRt pRt) {
            GetAgentFollowUpDtlRp _rp = new GetAgentFollowUpDtlRp();
            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAgentFollowUpDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetAgentFollowUpTeamMemberListRp GetAgentFollowUpTeamMemberList(GetAgentFollowUpTeamMemberListRt pRt) {
            GetAgentFollowUpTeamMemberListRp _rp = new GetAgentFollowUpTeamMemberListRp();
            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAgentFollowUpTeamMemberList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetAgentFollowUpRp SetAgentFollowUp(SetAgentFollowUpRt pRt, ActionType type) {
            SetAgentFollowUpRp _rp = new SetAgentFollowUpRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetAgentFollowUp(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetAgentFollowUpDtlRp SetAgentFollowUpDtl(SetAgentFollowUpDtlRt pRt, ActionType type) {
            SetAgentFollowUpDtlRp _rp = new SetAgentFollowUpDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetAgentFollowUpDtl(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 投訴管理
        public GetComplaintRp GetComplaint(GetComplaintRt rt) {
            GetComplaintRp _rp = new GetComplaintRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetComplaint(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetComplaintLstRp GetComplaintLst(GetComplaintLstRt rt) {
            GetComplaintLstRp _rp = new GetComplaintLstRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetComplaintLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetComplaintFollowRp GetComplaintFollow(GetComplaintFollowRt rt) {
            GetComplaintFollowRp _rp = new GetComplaintFollowRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetComplaintFollow(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetComplaintFollowLstRp GetComplaintFollowLst(GetComplaintFollowLstRt rt) {
            GetComplaintFollowLstRp _rp = new GetComplaintFollowLstRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetComplaintFollowLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetComplaintUserLstRp GetComplaintUserLst(GetComplaintUserLstRt rt) {
            GetComplaintUserLstRp _rp = new GetComplaintUserLstRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetComplaintUserLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetComplaintRp SetComplaint(SetComplaintRt pRt, ActionType type) {
            SetComplaintRp _rp = new SetComplaintRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetComplaint(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetComplaintFollowRp SetComplaintFollow(SetComplaintFollowRt pRt, ActionType type) {
            SetComplaintFollowRp _rp = new SetComplaintFollowRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetComplaintFollow(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region 集團意見及需求管理
        public GetAdviceLstRp GetAdviceLst(GetAdviceLstRt rt) {
            GetAdviceLstRp _rp = new GetAdviceLstRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAdviceLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAdviceRp GetAdvice(GetAdviceRt rt) {
            GetAdviceRp _rp = new GetAdviceRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAdvice(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetAdviceRp SetAdvice(SetAdviceRt pRt, ActionType type) {
            SetAdviceRp _rp = new SetAdviceRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetAdvice(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRptAdviceRp GetRptAdvice(GetRptAdviceRt pRt) {
            var _rp = new GetRptAdviceRp();
            var _msg = string.Empty;

            try {
                var _filterLst = new Dictionary<string, string> {
                    { "pDeptCd", pRt.pDeptCd },
                    { "pFromDate", pRt.pFromDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pToDate", pRt.pToDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pAdviceStatus", pRt.pAdviceStatus}
                };

                var pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

                var _info = new ReportInfo();
                _rp.wData = _info.GetAdvicetReport(pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }

        //public SetAdviceFollowRp SetAdviceFollow(SetAdviceFollowRt pRt) {
        //    var _rp = new SetAdviceFollowRp();

        //    try {
        //        var _errMsg = string.Empty;
        //        var _errCode = default(int?);

        //        var _info = new OtherInfo();
        //        _rp.wLst = _info.SetAdviceFollow(pRt, ref _errCode, ref _errMsg);
        //        _rp.msg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = _errMsg;
        //    } catch (Exception e) {
        //        _rp.msg = e.Message;
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAdviceFollowRp GetAdviceFollow(GetAdviceFollowRt pRt) {
        //    var _rp = new GetAdviceFollowRp();

        //    try {
        //        var _errMsg = string.Empty;
        //        var _errCode = default(int?);

        //        var _info = new OtherInfo();
        //        _rp.wLst = _info.GetAdviceFollow(pRt, ref _errMsg);
        //        _rp.msg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = _errMsg;
        //    } catch (Exception e) {
        //        _rp.msg = e.Message;
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAdviceFollowLstRp GetAdviceFollowLst(GetAdviceFollowLstRt pRt) {
        //    var _rp = new GetAdviceFollowLstRp();

        //    try {
        //        var _errMsg = string.Empty;
        //        var _errCode = default(int?);

        //        var _info = new OtherInfo();
        //        _rp.wLst = _info.GetAdviceFollowLst(pRt, ref _errMsg);
        //        _rp.msg = string.IsNullOrWhiteSpace(_errMsg) ? "OK" : _errMsg;
        //        _rp.ErrCode = _errCode;
        //        _rp.msg = _errMsg;
        //    } catch (Exception e) {
        //        _rp.msg = e.Message;
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}
        #endregion

        #region 積分買賣管理
        public GetPointsTradingLstRp GetPointsTradingLst(GetPointsTradingLstRt rt) {
            GetPointsTradingLstRp _rp = new GetPointsTradingLstRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTradingLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetPointsTradingRp GetPointsTrading(GetPointsTradingRt rt) {
            GetPointsTradingRp _rp = new GetPointsTradingRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTrading(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetPointsTradingRp SetPointsTrading(SetPointsTradingRt pRt, ActionType type) {
            SetPointsTradingRp _rp = new SetPointsTradingRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetPointsTrading(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPointsTradingRemarksRp GetPointsTradingRemarks(GetPointsTradingRemarksRt rt) {
            GetPointsTradingRemarksRp _rp = new GetPointsTradingRemarksRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTradingRemarks(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPointsTradingRemarksLstRp GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt rt) {
            GetPointsTradingRemarksLstRp _rp = new GetPointsTradingRemarksLstRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTradingRemarksLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPointsTradingHistoryLstRp GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt rt) {
            GetPointsTradingHistoryLstRp _rp = new GetPointsTradingHistoryLstRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTradingHistoryLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetPointsTradingHistoryRp GetPointsTradingHistory(GetPointsTradingHistoryRt rt) {
            GetPointsTradingHistoryRp _rp = new GetPointsTradingHistoryRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetPointsTradingHistory(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetPointsTradingRemarksRp SetPointsTradingRemarks(SetPointsTradingRemarksRt pRt, ActionType type) {
            SetPointsTradingRemarksRp _rp = new SetPointsTradingRemarksRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetPointsTradingRemarks(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetPointsTradingHistoryRp SetPointsTradingHistory(SetPointsTradingHistoryRt pRt, ActionType type) {
            SetPointsTradingHistoryRp _rp = new SetPointsTradingHistoryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.SetPointsTradingHistory(pRt, type, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRptPointsTradingRp GetRptPointsTrading(GetRptPointsTradingRt pRt) {
            var _rp = new GetRptPointsTradingRp();
            var _msg = string.Empty;

            try {
                var _filterLst = new Dictionary<string, string> {
                    { "pAgentCodeIn", pRt.pAgentCodeIn },
                    { "pTradingStatus", pRt.pTradingStatus },
                    { "pTradingType", pRt.pTradingType},
                    { "pFromDateTime", pRt.pFromDateTime?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pToDateTime", pRt.pToDateTime?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pStatus", $"{pRt.pStatus}"},
                    { "pPageSize", $"{pRt.bPageSize}"},
                    { "pPageNum", $"{pRt.bPageNum}"}
                };

                var pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

                var _info = new ReportInfo();
                _rp.wData = _info.GetPointsTradingReport(pXMLFilter, pRt.bLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }

        #endregion

        #region Process List
        public GetProcessLstRp GetProcessLst(GetProcessLstRt rt) {
            GetProcessLstRp _rp = new GetProcessLstRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetProcessLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region Complaint
        public GetCompByUserRp GetCompByUser(GetCompByUserRt pRt) {
            GetCompByUserRp _rp = new GetCompByUserRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetCompByUser(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCompByUserRidRp GetCompByUserRid(GetCompByUserRidRt pRt) {
            GetCompByUserRidRp _rp = new GetCompByUserRidRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetCompByUserRid(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRptComplaintRp GetRptComplaint(GetRptComplaintRt pRt) {
            var _rp = new GetRptComplaintRp();
            var _msg = string.Empty;

            try {
                var _filterLst = new Dictionary<string, string> {
                    { "pRefNo", pRt.pRefNo },
                    { "pAgentCodeIn", pRt.pAgentCodeIn },
                    { "pFromDate", pRt.pFromDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pToDate", pRt.pToDate?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pComplaintStatus", pRt.pComplaintStatus},
                    { "pStatus", $"{pRt.pStatus}"}
                };

                var pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

                var _info = new ReportInfo();
                _rp.wData = _info.GetComplaintReport(pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }
        #endregion

        #region Agent Auth
        public GetAgentAuthList_ByAgentCodeRp GetAgentAuthList_ByAgentCode(GetAgentAuthList_ByAgentCodeRt pRt) {
            GetAgentAuthList_ByAgentCodeRp _rp = new GetAgentAuthList_ByAgentCodeRp();

            string _msg = String.Empty;

            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region User Maser
        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            GetUsers_ByDeptRp _rp = new GetUsers_ByDeptRp();
            string _msg = String.Empty;
            try {
                OtherInfo _info = new OtherInfo();
                _rp.wLst = _info.GetUsers_ByDept(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion
    }
}
