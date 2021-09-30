using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.SettlementContext;
using RollsMary.Data.Infos.Settlement;
using RollsMary.Data.RequestModels.Settlement;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.Settlement;
using System;
using System.Collections.Generic;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "SettlementService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select SettlementService.svc or SettlementService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class SettlementService : ISettlementService {

        public GetChipRp GetChip(GetChipRt pRt) {
            GetChipRp _rp = new GetChipRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetChip(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollTypeRp GetRollType(GetRollTypeRt pRt) {
            GetRollTypeRp _rp = new GetRollTypeRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetRollType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleItemSetRp GetSettleItemSet(GetSettleItemSetRt pRt) {
            GetSettleItemSetRp _rp = new GetSettleItemSetRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleItemSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetSettleItemSetRp SetSettleItemSet(SetSettleItemSetRt pRt) {
            SetSettleItemSetRp _rp = new SetSettleItemSetRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleItemSet(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp GetSpecificCommissionApplicationAgentAndAgentFollowDetail(GetSpecificCommissionApplicationAgentAndAgentFollowDetailRt pRt) {
            GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp _rp = new GetSpecificCommissionApplicationAgentAndAgentFollowDetailRp();

            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSpecificCommissionApplicationAgentAndAgentFollowDetail(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rp = new GetAgentByCodeRp();
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetAgentByCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentByCodeWithStatusRp GetAgentByCodeWithStatus(GetAgentByCodeWithStatusRt pRt) {
            GetAgentByCodeWithStatusRp _rp = new GetAgentByCodeWithStatusRp();
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetAgentByCodeWithStatus(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            RollsMary.Wcf.ResponseModels.GenAccessTokenRp _rp = new RollsMary.Wcf.ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "SettlementService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp _rp = new RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetActiveReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "SettlementService_ActiveRpt", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "SettlementService_ActiveRpt", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp _rp = new RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "SettlementService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "SettlementService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        //public GetIOUPenaltyRp GetIOUPenalty(GetIOUPenaltyRt pRt) {
        //    GetIOUPenaltyRp _rp = new GetIOUPenaltyRp();
        //    string _msg = string.Empty;
        //    try {
        //        SettlementInfo _info = new SettlementInfo();
        //        _rp.wLst = _info.GetIOUPenalty(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        public GetIOUPenaltyListRp GetIOUPenaltyList(GetIOUPenaltyListRt pRt) {
            GetIOUPenaltyListRp _rp = new GetIOUPenaltyListRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUPenaltyList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUPenaltyRtnListRp GetIOUPenaltyRtnList(GetIOUPenaltyRtnListRt pRt) {
            GetIOUPenaltyRtnListRp _rp = new GetIOUPenaltyRtnListRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUPenaltyRtnList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUPenalty_ByRowIDRp GetIOUPenalty_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetIOUPenalty_ByRowIDRp _rp = new GetIOUPenalty_ByRowIDRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wResult = _info.GetIOUPenalty_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetIOUPenaltyRtnRp GetIOUPenaltyRtn(GetIOUPenaltyRtnRt pRt) {
            GetIOUPenaltyRtnRp _rp = new GetIOUPenaltyRtnRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUPenaltyRtn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUPenaltyDailyDtlRp GetIOUPenaltyDailyDtl(GetIOUPenaltyDailyDtlRt pRt) {
            GetIOUPenaltyDailyDtlRp _rp = new GetIOUPenaltyDailyDtlRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUPenaltyDailyDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTran_ByRefNoRp GetIOUTran_ByRefNo(GetIOUTran_ByRefNoRt pRt) {
            GetIOUTran_ByRefNoRp _rp = new GetIOUTran_ByRefNoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUTran_ByRefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSpecialIOUTran_ByRefNoTypeRp GetSpecialIOUTran_ByRefNoType(GetSpecialIOUTran_ByRefNoTypeRt pRt) {
            GetSpecialIOUTran_ByRefNoTypeRp _rp = new GetSpecialIOUTran_ByRefNoTypeRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSpecialIOUTran_ByRefNoType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetProcessSettleItemDrinkSetRp SetProcessSettleItemDrinkSet(SetProcessSettleItemDrinkSetRt pRt) {
            SetProcessSettleItemDrinkSetRp _rtn = new SetProcessSettleItemDrinkSetRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wResult = _info.SetProcessSettleItemDrinkSet(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public SetProcessIOUPenaltyRp SetProcessIOUPenalty(SetProcessIOUPenaltyRt pRt) {
            SetProcessIOUPenaltyRp _rtn = new SetProcessIOUPenaltyRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wResult = _info.SetProcessIOUPenalty(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public decimal? GetIOUPenaltyOutstanding(GetIOUPenaltyOutstandingRt pRt) {
            try {
                SettlementInfo _info = new SettlementInfo();
                return _info.GetIOUPenaltyOutstanding(pRt);
            } catch (Exception) {
                return null;
            }
        }

        public GetSettleItemDrinkSetLstRp GetSettleItemDrinkSetLst(GetSettleItemDrinkSetLstRt pRt) {
            GetSettleItemDrinkSetLstRp _rtn = new GetSettleItemDrinkSetLstRp();
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetSettleItemDrinkSetLst(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetSettleItemDrinkSetRp GetSettleItemDrinkSet(GetSettleItemDrinkSetRt pRt) {
            GetSettleItemDrinkSetRp _rtn = new GetSettleItemDrinkSetRp();
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetSettleItemDrinkSet(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public string SetSettleItemDrinkSet(SetSettleItemDrinkSetRt pRt) {
            string _rtn = string.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetSettleItemDrinkSet(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetSettleItemSetOtherRp GetSettleItemSetOther(GetSettleItemSetOtherRt pRt) {
            GetSettleItemSetOtherRp _rp = new GetSettleItemSetOtherRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleItemSetOther(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleItemSetOther_ByRowIDRp GetSettleItemSetOther_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetSettleItemSetOther_ByRowIDRp _rp = new GetSettleItemSetOther_ByRowIDRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleItemSetOther_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public string SetSettleItemSetOther(SetSettleItemSetOtherRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetSettleItemSetOther(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public string SetProcessSettleTran(SetSettleTranRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            //string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetProcessSettleTran(pRt, ref _ErrCode, ref _rtn);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_rtn ?? "");
            }
            return _rtn;
        }

        public string SetSettleTran(SetSettleTranRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            //string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleTran(pRt, ref _ErrCode, ref _rtn);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_rtn ?? "");
            }
            return _rtn;
        }

        public GetIOUPenaltySetListRp GetIOUPenaltySetList(GetIOUPenaltySetListRt pRt) {
            GetIOUPenaltySetListRp _rp = new GetIOUPenaltySetListRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetIOUPenaltySetList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetBFTranRp GetBFTran(GetBFTranRt pRt) {
            GetBFTranRp _rp = new GetBFTranRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.mLst = _info.GetBFTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetBFTran_ByRowIDRp GetBFTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTran_ByRowIDRp _rp = new GetBFTran_ByRowIDRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wResult = _info.GetBFTran_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetBFTranRtn_ByBFRIDRp GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTranRtn_ByBFRIDRp _rp = new GetBFTranRtn_ByBFRIDRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.mLst = _info.GetBFTranRtn_ByBFRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetBFTranOutStandingRp GetBFTranOutStanding(GetBFTranOutStandingRt pRt) {
            GetBFTranOutStandingRp _rp = new GetBFTranOutStandingRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wResult = _info.GetBFTranOutStanding(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public SetAdditionalFeeExpTranRp SetAdditionalFeeExpTran(SetAdditionalFeeExpTranRt pRt) {
            SetAdditionalFeeExpTranRp _rp = new SetAdditionalFeeExpTranRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetAdditionalFeeExpTran(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public string SetBFTran(SetBFTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetBFTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetIOUPenalyteSet(SetIOUPenalyteSetRt pRt) {
            string _rtn = string.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetIOUPenalyteSet(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public string UpdIOU_CreditDay_Rate(UpdIOU_CreditDay_RateRt pRt) {
            string _msg = string.Empty;
            string _rtn = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.UpdIOU_CreditDay_Rate(pRt, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetRollingAgentForMonthlyAdjustRp GetRollingAgentForMonthlyAdjust(GetRollingAgentForMonthlyAdjustRt pRt) {
            GetRollingAgentForMonthlyAdjustRp _rp = new GetRollingAgentForMonthlyAdjustRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetRollingAgentForMonthlyAdjust(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetProcessRollingAgentForMonthlyAdjust(SetProcessRollingAgentForMonthlyAdjustRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetProcessRollingAgentForMonthlyAdjust(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public SettleInstantSetRp GetSettleInstantSet(GetSettleInstantSetRt pRt) {
            SettleInstantSetRp _rp = new SettleInstantSetRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetSettleInstantPointExpenseRp GetSettleInstantPointExpense(GetSettleInstantPointExpenseRt pRt) {
            GetSettleInstantPointExpenseRp _rp = new GetSettleInstantPointExpenseRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantPointExpense(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleInstantPointExpense_ByTranNoRp GetSettleInstantPointExpense_ByTranNo(GetSettleInstantPointExpense_ByTranNoRt pRt) {
            GetSettleInstantPointExpense_ByTranNoRp _rp = new GetSettleInstantPointExpense_ByTranNoRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantPointExpense_ByTranNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SettleInstantSetRp SetSettleInstantSet(SetSettleInstantSetRt pRt) {
            SettleInstantSetRp _rp = new SettleInstantSetRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleInstantSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCompRateByLineGrpRp GetCompRateByLineGrp(GetCompRateByLineGrpRt pRt) {
            GetCompRateByLineGrpRp _rp = new GetCompRateByLineGrpRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetCompRateByLineGrp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleTranRp GetSettleTran(GetSettleTranRt pRt) {
            GetSettleTranRp _rp = new GetSettleTranRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCommissionSummaryRp GetCommissionSummary(GetCommissionSummaryRt pRt) {
            GetCommissionSummaryRp _rp = new GetCommissionSummaryRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetCommissionSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleTranDtlSumRp GetSettleTranDtlSum(GetSettleTranDtlSumRt pRt) {
            GetSettleTranDtlSumRp _rp = new GetSettleTranDtlSumRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranDtlSum(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleLocationPeriodRp GetSettleLocationPeriod(GetSettleLocationPeriodRt pRt) {
            GetSettleLocationPeriodRp _rp = new GetSettleLocationPeriodRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleLocationPeriod(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummary_IOUStatusRp GetAgentSummary_IOUStatus(GetAgentSummary_IOUStatusRt pRt) {
            GetAgentSummary_IOUStatusRp _rp = new GetAgentSummary_IOUStatusRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetAgentSummary_IOUStatus(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCommissionCardRp GetCommissionCard(GetCommissionCardRt pRt) {
            GetCommissionCardRp _rp = new GetCommissionCardRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wHasCard = _info.GetCommissionCard(pRt, ref _msg).Count > 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wHasCard = false;
            }

            return _rp;
        }

        public string UpdateMSYSValueByRowID(UpdateMSYSValueByRowIDRt pRt) {
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _info.UpdateMSYSValueByRowID(pRt, ref _msg);
                return _msg;
            } catch (Exception _ex) {
                return (_ex.Message ?? "") + (_msg ?? "");
            }
        }

        public RollsMary.Wcf.ResponseModels.SetBaseRp UpdateCustomerForSettleTranInstant(SetSettleInstantInfoRt pRt) {
            RollsMary.Wcf.ResponseModels.SetBaseRp _rp = new RollsMary.Wcf.ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.ReturnRowID = _info.UpdateCustomerForSettleTranInstant(pRt, ref _errCode, ref _msg) ?? 0;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public int? GetMthEndPeriod(GetMthEndPeriodRt pRt) {
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                return _info.GetMthEndPeriod(pRt, ref _msg);
            } catch (Exception) {
                return null;
            }
        }

        public string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt) {
            string _msg = String.Empty;

            try {
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                return _info.WriteUserEnquiryLog(pRt, ref _msg);
            } catch (Exception _ex) {
                return _ex.Message;
            }
        }

        public GetSettlementCurrListRp GetSettlementCurrList(GetSettlementCurrListRt pRt) {
            GetSettlementCurrListRp _rp = new GetSettlementCurrListRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettlementCurrList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettlementCurrLstRp GetSettlementCurrLst(GetSettlementCurrLstRt pRt) {
            GetSettlementCurrLstRp _rp = new GetSettlementCurrLstRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettlementCurrLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public bool CheckSettleItemFinish(CheckSettleItemFinishRt pRt) {
            bool _rp = false;
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp = _info.CheckSettleItemFinish(pRt, ref _msg);
            } catch (Exception) {
                return false;
            }
            return _rp;
        }

        public GetMthEndServiceLogRp GetMthEndServiceLog(GetMthEndServiceLogRt pRt) {
            GetMthEndServiceLogRp _rp = new GetMthEndServiceLogRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetMthEndServiceLog(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMthEndInfoRp GetMthEndInfo(GetMthEndInfoRt pRt) {
            GetMthEndInfoRp _rp = new GetMthEndInfoRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetMthEndInfo(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string[] GetMthEndRecCount(GetMthEndRecCountRt pRt) {
            string _msg = string.Empty;
            string[] _rtn = { string.Empty, string.Empty, string.Empty };
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.GetMthEndRecCount(pRt, ref _msg);
            } catch (Exception) {
            }
            return _rtn;
        }

        public string spzDelMthEndInfo(spzDelMthEndInfoRt pRt) {
            string _msg = string.Empty;
            int? _errCode = 0;
            string[] _rtn = { string.Empty, string.Empty, string.Empty };
            try {
                SettlementInfo _info = new SettlementInfo();
                _msg = _info.spzDelMthEndInfo(pRt, ref _errCode, ref _msg);
            } catch (Exception) {
            }
            return _msg;
        }

        public GetSettleInstantInfoRp GetSettleInstantInfo(GetSettleInstantInfoRt pRt) {
            GetSettleInstantInfoRp _rp = new GetSettleInstantInfoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public spqGetSettleInstantInfoRp spqGetSettleInstantInfo(spqGetSettleInstantInfoRt pRt) {
            spqGetSettleInstantInfoRp _rp = new spqGetSettleInstantInfoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.spqGetSettleInstantInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetSettleInstantRp SetSettleInstant(SetSettleInstantRt pRt) {
            SetSettleInstantRp _rp = new SetSettleInstantRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleInstant(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetSettleInstantV2Rp SetSettleInstantV2(SetSettleInstantV2Rt pRt) {
            SetSettleInstantV2Rp _rp = new SetSettleInstantV2Rp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleInstantV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCustomerForSTRp GetCustomerForST(GetCustomerForSTRt pRt) {
            GetCustomerForSTRp _rp = new GetCustomerForSTRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetCustomerForST(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                //Load Photo
                if (_rp.wRecordCount > 0) {
                    RollsMary.Data.Infos.Base.BaseInfo _info2 = new RollsMary.Data.Infos.Base.BaseInfo();
                    var _lst = _info2.GetDocumentByCategoryType(new RollsMary.Data.RequestModels.Base.GetDocumentByCategoryTypeRt() {
                        pCategory = FileCategory.CUSTOMER.ToString(),
                        pRefRID = _rp.wLst[0].RowID,
                        pType = FileType.ID.ToString(),
                        bPageNum = 1,
                        bPageSize = 20
                    }, ref _msg);
                    for (int i = 0; i < _lst.Count; i++) {
                        //FileServerHelper fileServerHelper = new FileServerHelper();
                        //byte[] byteFile = fileServerHelper.ReadFileFromFileServer(_lst[i].wCategory, _lst[i].wRefRID.ToString(), _lst[i].wType,
                        //    (long)_lst[i].RowID, _lst[i].wDocExt);

                        _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                        _rp.wByteFileLst.Add(_lst[i].wFileData.ToArray());
                    }
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranInstantBySettleTranNoRp GetSettleTranInstantBySettleTranNo(GetSettleTranInstantBySettleTranNoRt pRt) {
            GetSettleTranInstantBySettleTranNoRp _rp = new GetSettleTranInstantBySettleTranNoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranInstantBySettleTranNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranInstantRp GetSettleTranInstant(GetSettleTranInstantRt pRt) {
            GetSettleTranInstantRp _rp = new GetSettleTranInstantRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranInstant(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetUpdateCustomerForSettleTranInstantRp SetUpdateCustomerForSettleTranInstant(SetUpdateCustomerForSettleTranInstantRt pRt) {
            var _rp = new SetUpdateCustomerForSettleTranInstantRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                var newRow = _info.SetUpdateCustomerForSettleTranInstant(pRt, ref _msg);
                _rp.wNewRow = newRow;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wNewRow = 0;
            }
            return _rp;
        }

        public SetUpdateInstantConfirmPrintOutRp SetUpdateInstantConfirmPrintOut(SetUpdateInstantConfirmPrintOutRt pRt) {
            var _rp = new SetUpdateInstantConfirmPrintOutRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetUpdateInstantConfirmPrintOut(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string SetGroupMarkerSettle(SetGroupMarkerSettleRt pRt) {
            //var _rp = new SetGroupMarkerSettleRp();
            string _rtn = String.Empty;
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetGroupMarkerSettle(pRt, ref _errCode, ref _msg);

            } catch (Exception _ex) {
                _rtn = (_ex.Source ?? "") + (_msg ?? "");

            }
            return _rtn;
        }

        public string SetGenGroupMarkerSettle(SetGenGroupMarkerSettleRt pRt) {
            string _rtn = String.Empty;
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn = _info.SetGenGroupMarkerSettle(pRt, ref _errCode, ref _msg);

            } catch (Exception _ex) {
                _rtn = (_ex.Source ?? "") + (_msg ?? "");

            }
            return _rtn;

        }




        public GetSettleInstantPrintOutRp GetSettleInstantPrintOut(GetSettleInstantPrintOutRt pRt) {
            var _rp = new GetSettleInstantPrintOutRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantPrintOut(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleInstantRollingRp GetSettleInstantRolling(GetSettleInstantRollingRt pRt) {
            var _rp = new GetSettleInstantRollingRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantRolling(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetSettleInstantRollingV2Rp GetSettleInstantRollingV2(GetSettleInstantRollingV2Rt pRt) {
            var _rp = new GetSettleInstantRollingV2Rp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantRollingV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetGroupMarkerSettleRp GetGroupMarkerSettle(GetGroupMarkerSettleRt pRt) {
            var _rp = new GetGroupMarkerSettleRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetGroupMarkerSettle(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetGroupMarkerSettleDtlRp GetGroupMarkerSettleDtl(GetGroupMarkerSettleRt pRt) {
            var _rp = new GetGroupMarkerSettleDtlRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetGroupMarkerSettleDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleInstantRollingDtlRp GetSettleInstantRollingDtl(GetSettleInstantRollingDtlRt pRt) {
            var _rp = new GetSettleInstantRollingDtlRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantRollingDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetShiftAuthHasRightRp GetShiftAuthHasRight(GetShiftAuthHasRighRt pRt) {
            var _rp = new GetShiftAuthHasRightRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetShiftAuthHasRight(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public GetAgentCommByDrinkGrpRp GetAgentCommByDrinkGrp(GetAgentCommByDrinkGrpRt pRt) {
            var _rp = new GetAgentCommByDrinkGrpRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetAgentCommByDrinkGrp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public GetCustomerByAgentCodeInRp GetCustomerByAgentCodeIn(GetCustomerByAgentCodeInRt pRt) {
            var _rp = new GetCustomerByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetCustomerByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public GetSMSSentSuccessfulRp GetSMSSentSuccessful(GetSMSSentSuccessfulRt pRt) {
            var _rp = new GetSMSSentSuccessfulRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetSMSSentSuccessful(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public GetSettleInstantSetManilaRp GetSettleInstantSetManila(GetSettleInstantSetManilaRt pRt) {
            var _rp = new GetSettleInstantSetManilaRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetSettleInstantSetManila(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        public GetSettlePeriodListRp GetSettlePeriodList(GetSettlePeriodListRt pRt) {
            var _rp = new GetSettlePeriodListRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.m_lst = _info.GetSettlePeriodList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.m_lst = null;
            }
            return _rp;
        }

        #region 回贈

        public GetCalcChipTranInterestRp GetCalcChipTranInterest(GetCalcChipTranInterestRt pRt) {
            var _rp = new GetCalcChipTranInterestRp();
            string _msg = string.Empty;
            int? _rtnCode = 0;
            string _rtnBatchNo = "";
            try {
                SettlementInfo _info = new SettlementInfo();
                //_rp.wLst = _info.GetCalcChipTranInterest(pRt, ref _rtnCode, ref _msg);
                _rp.wLst = _info.GetCalcChipTranInterest(pRt, ref _rtnBatchNo, ref _rtnCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetChipIntTmpBatchNoRp GetChipIntTmpBatchNo(GetChipIntTmpBatchNoRt pRt) {
            var _rp = new GetChipIntTmpBatchNoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetChipIntTmpBatchNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.CountRp GetChipIntTmpCount(GetChipIntTmpCountRt pRt) {
            var _rp = new RollsMary.Wcf.ResponseModels.CountRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.Count = _info.GetChipIntTmpCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.Count = null;
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.CountRp GetChipTranForInterestCount(GetChipTranForInterestRt pRt) {
            var _rp = new RollsMary.Wcf.ResponseModels.CountRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.Count = _info.GetChipTranForInterest(pRt, ref _msg).Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.Count = null;
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.CountRp GetChipTranForChkDuplicateRunInterestCount(GetChipTranForChkDuplicateRunInterestRt pRt) {
            var _rp = new RollsMary.Wcf.ResponseModels.CountRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.Count = _info.GetChipTranForChkDuplicateRunInterest(pRt, ref _msg).Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.Count = null;
            }
            return _rp;
        }

        public GetChipTranForInterestRp GetChipTranForInterest(GetChipTranForInterestRt pRt) {
            var _rp = new GetChipTranForInterestRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetChipTranForInterest(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetInterestRateRp GetInterestRate(GetInterestRateRt pRt) {
            var _rp = new GetInterestRateRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetInterestRate(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetChipTranInterestRp GetChipTranInterest(GetChipTranInterestRt pRt) {
            var _rp = new GetChipTranInterestRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetChipTranInterest(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #endregion 回贈

        public GetAgentByCodeInRp GetAgentByCodeIn(GetAgentByCodeInRt pRt) {
            var _rp = new GetAgentByCodeInRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetAgentByCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #region 月結-->贈送積分管理

        public GetBonusPointsRp GetBonusPoints(GetBonusPointsRt pRt) {
            GetBonusPointsRp _rp = new GetBonusPointsRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBonusPoints(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBonusPoints_ByRowIDRp GetBonusPoints_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBonusPoints_ByRowIDRp _rp = new GetBonusPoints_ByRowIDRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBonusPoints_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetBonusPoints(SetBonusPointsRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.ReturnRowID = _info.SetBonusPoints(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        #endregion 月結-->贈送積分管理

        public GetBonusPointsLogRp GetBonusPointsLog(GetBonusPointsLogRt pRt) {
            var _rp = new GetBonusPointsLogRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBonusPointsLog(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetBonusPointsLog(SetBonusPointsLogRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            var _rtn = new ResponseModels.SetBaseRp();

            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.ReturnRowID = _info.SetBonusPointsLog(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public ResponseModels.OnlyMsgRp GenBonusPoints(GenBonusPointsRt pRt) {
            string _msg = String.Empty;
            var _rtn = new ResponseModels.OnlyMsgRp();

            try {
                SettlementInfo _info = new SettlementInfo();
                _info.GenBonusPoints(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetComplexCommSummaryRp GetComplexCommSummary(GetComplexCommSummaryRt pRt) {
            GetComplexCommSummaryRp _rp = new GetComplexCommSummaryRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetComplexCommSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GeteSettleTranAdditionalFeeRp GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt) {
            GeteSettleTranAdditionalFeeRp _rp = new GeteSettleTranAdditionalFeeRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GeteSettleTranAdditionalFee(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcesseSettleTranAdditionalFeeRp SetProcesseSettleTranAdditionalFee(SetProcesseSettleTranAdditionalFeeRt pRt) {
            SetProcesseSettleTranAdditionalFeeRp _rp = new SetProcesseSettleTranAdditionalFeeRp();
            int? _code = 0;
            string _msg = String.Empty;
            long? _returnRID = 0;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetProcesseSettleTranAdditionalFee(pRt, ref _code, ref _msg, ref _returnRID);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetSettleTranComplexRp GetSettleTranComplexLst(GetSettleTranComplexRt pRt) {
            GetSettleTranComplexRp _rp = new GetSettleTranComplexRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranComplexLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleTranMgmDtlRp GetSettleTranMgmDtl(GetSettleTranMgmDtlRt pRt) {
            GetSettleTranMgmDtlRp _rp = new GetSettleTranMgmDtlRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranMgmDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetInstantCardRp GetDefaultInstantCardByAgentCodeIn(GetInstantCardRt pRt) {
            GetInstantCardRp _rp = new GetInstantCardRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wAgentCodeIn = _info.GetDefaultInstantCardByAgentCodeIn(pRt, ref _msg);
                //_rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wAgentCodeIn = null;
            }

            return _rp;
        }

        public SetSettleTranComplexRp SetSettleTranPaid(SetSettleTranPaidRt pRt) {
            SetSettleTranComplexRp _rp = new SetSettleTranComplexRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wTranPaidLst = _info.SetSettleTranPaid(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wTranPaidLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wTranPaidLst = null;
            }

            return _rp;
        }

        public GetSettleTranByGuidRp GetSettleTranByGuid(GetSettleTranByGuidRt pRt) {
            GetSettleTranByGuidRp _rp = new GetSettleTranByGuidRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPenaltyCentreRp SetPenaltyCentre(SetPenaltyCentreRt pRt) {
            SetPenaltyCentreRp _rtn = new SetPenaltyCentreRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wResult = _info.SetPenaltyCentre(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public GetMthEndFxRateRp GetMthEndFxRate(GetMthEndFxRateRt pRt) {
            GetMthEndFxRateRp _rp = new GetMthEndFxRateRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetMthEndFxRate(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOutstandingBFPointListByAgent_SettlementRp GetOutstandingBFPointListByAgent_Settlement(GetOutstandingBFPointListByAgent_SettlementRt pRt) {
            GetOutstandingBFPointListByAgent_SettlementRp _rp = new GetOutstandingBFPointListByAgent_SettlementRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetOutstandingBFPointListByAgent_Settlement(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt) {
            SetMthEndFxRateRp _rtn = new SetMthEndFxRateRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.SetMthEndFxRate(pRt, ref _ErrCode, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public SetSettleTranAdminModeRp SetSettleTranAdminMode(SetSettleTranAdminModeRt pRt) {
            SetSettleTranAdminModeRp _rtn = new SetSettleTranAdminModeRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.SetSettleTranAdminMode(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetIOUTran_RemainRp GetIOUTran_Remain(GetIOUTran_RemainRt pRt) {
            GetIOUTran_RemainRp _rtn = new GetIOUTran_RemainRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetIOUTran_Remain(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        #region 月結-->積分調整管理
        public GetBFTranLstRp GetBFTranLst(GetBFTranLstRt pRt) {
            GetBFTranLstRp _rp = new GetBFTranLstRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBFTranLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBFTranTransfer_ByRowIDRp GetBFTranTransfer_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTranTransfer_ByRowIDRp _rp = new GetBFTranTransfer_ByRowIDRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wResult = _info.GetBFTranTransfer_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetBFTranTransferLstRp GetBFTranTransferLst(GetBFTranTransferLstRt pRt) {
            GetBFTranTransferLstRp _rp = new GetBFTranTransferLstRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBFTranTransferLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessBFTranTransfer(SetProcessBFTranTransferRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            var _rtn = new ResponseModels.OnlyMsgRp();

            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetProcessBFTranTransfer(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetBFTran_ByGuidRp GetBFTran_ByGuid(GetBFTran_ByGuidRt pRt) {
            GetBFTran_ByGuidRp _rp = new GetBFTran_ByGuidRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetBFTran_ByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region 綜合出糧-->找本月消費
        public GetSettleTranExpenseRp GetSettleTranExpense(GetSettleTranExpenseRt pRt) {
            GetSettleTranExpenseRp _rp = new GetSettleTranExpenseRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranExpense(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        public SetGroupMarkerTradeRp SetGroupMarkerTrade(SetGroupMarkerTradeRt pRt) {
            SetGroupMarkerTradeRp _rtn = new SetGroupMarkerTradeRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.SetGroupMarkerTrade(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetChip_ByLocationRp GetChip_ByLocation(GetChip_ByLocationRt pRt) {
            GetChip_ByLocationRp _rtn = new GetChip_ByLocationRp();

            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetChip_ByLocation(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public ResponseModels.OnlyMsgRp SetSettleItemSet_Special(SetSettleItemSet_SpecialRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleItemSet_Special(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEasyBetMthEndInfoRp GetEasyBetMthEndInfo(GetEasyBetMthEndInfoRt pRt) {
            GetEasyBetMthEndInfoRp _rtn = new GetEasyBetMthEndInfoRp();

            string _msg = String.Empty;
            string _res = String.Empty;
            int? _ErrCode = 0;

            try {
                SettlementInfo _info = new SettlementInfo();
                SetServiceLogRt _logRt = new SetServiceLogRt();
                List<SetServiceLogResult> _logResult = new List<SetServiceLogResult>();
                GetServiceLogResult _logData = new GetServiceLogResult();
                List<GetServiceLogResult> _logDataLst = new List<GetServiceLogResult>();
                _logData.wAgentCodeIn = "";
                _logData.wStartDateTime = DateTime.UtcNow.AddHours(8);
                _logData.wTryRun = '0';
                _logData.wUpdBy = pRt.pUpdBy;
                _logData.wYearMth = pRt.pYearMth;
                _logData.wLineGrp = "";
                _logData.wLocationGrp = "ALL";
                _logData.wProcessName = "spa.SetEasyBetMthEndInfo";
                _logDataLst.Add(_logData);
                _logRt.pData = _logDataLst;
                _logRt.pUpdBy = pRt.pUpdBy;
                _logRt.bActionType = 'I';
                _logRt.bMainCompNo = pRt.bMainCompNo;
                _logResult = _info.SetServiceLog(_logRt, ref _ErrCode, ref _msg);
                _res = _info.GetEasyBetMthEndInfo(pRt, ref _msg);
                if (_res != "") {
                    GetEasyBetMthEndInfoRp _resObj = JsonConvert.DeserializeObject<GetEasyBetMthEndInfoRp>(_res);
                    if (_resObj != null) {
                        _info.SetEasyBetMthEndInfo(_resObj.wLst, pRt.pYearMth, ref _msg);
                    }

                    _logRt = new SetServiceLogRt();
                    if (_logResult.Count > 0)
                        _logData.RowID = _logResult[0].RowID ?? 0;
                    _logRt.bActionType = 'U';
                    _logData.wEndDateTime = DateTime.UtcNow.AddHours(8);
                    _logDataLst = new List<GetServiceLogResult>();
                    _logDataLst.Add(_logData);
                    _logRt.pData = _logDataLst;
                    _logResult = _info.SetServiceLog(_logRt, ref _ErrCode, ref _msg);
                }
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetServiceLogRp GetServiceLog(GetServiceLogRt pRt) {
            GetServiceLogRp _rp = new GetServiceLogRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetServiceLog(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string SetEasyBetMthEndSettle(SetEasyBetMthEndSettleRt pRt) {
            string _msg = string.Empty;
            int? _rtnCode = 0;
            string _rtnBatchNo = "";
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetEasyBetMthEndSettle(pRt, ref _rtnBatchNo, ref _rtnCode, ref _msg);
                _msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _msg = (_ex.Source ?? "") + (_msg ?? "");
            }
            return _msg;
        }

        public GetSettleInstantCommSetLstRp GetSettleInstantCommSetLst(GetSettleInstantCommSetLstRt pRt) {
            GetSettleInstantCommSetLstRp _rp = new GetSettleInstantCommSetLstRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantCommSetLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public OnlyMsgRp SetSettleInstantCommSet(SetSettleInstantCommSetRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleInstantCommSet(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public OnlyMsgRp SetSettleInstantCommSetProcess(SetSettleInstantCommSetProcessRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleInstantCommSetProcess(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetSettleInstantCardSetLstRp GetSettleInstantCardSetLst(GetSettleInstantCardSetLstRt pRt) {
            GetSettleInstantCardSetLstRp _rp = new GetSettleInstantCardSetLstRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstantCardSetLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public OnlyMsgRp SetSettleInstantCardSet(SetSettleInstantCardSetRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleInstantCardSet(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public OnlyMsgRp SetSettleInstantCardSetProcess(SetSettleInstantCardSetProcessRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new ResponseModels.OnlyMsgRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _info.SetSettleInstantCardSetProcess(pRt, ref _errCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetSettleInstantCardSetLst_ByAgentRp GetSettleInstantCardSetLst_ByAgent(GetSettleInstantCardSetLst_ByAgentRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new GetSettleInstantCardSetLst_ByAgentRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetSettleInstantCardSetLst_ByAgent(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetSettleInstantRollingV3Rp GetSettleInstantRollingV3(GetSettleInstantRollingV3Rt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new GetSettleInstantRollingV3Rp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetSettleInstantRollingV3(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetSettleInstantRollingV3_ByTranNoRp GetSettleInstantRollingV3_ByTranNo(GetSettleInstantRollingV3_ByTranNoRt pRt) {
            string _msg = String.Empty;
            int? _errCode = 0;

            var _rtn = new GetSettleInstantRollingV3_ByTranNoRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetSettleInstantRollingV3_ByTranNo(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public SetSettleInstantV3Rp SetSettleInstantV3(SetSettleInstantV3Rt pRt) {
            SetSettleInstantV3Rp _rp = new SetSettleInstantV3Rp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleInstantV3(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetSettleInstantV3_ByTranNoRp SetSettleInstantV3_ByTranNo(SetSettleInstantV3_ByTranNoRt pRt) {
            SetSettleInstantV3_ByTranNoRp _rp = new SetSettleInstantV3_ByTranNoRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.SetSettleInstantV3_ByTranNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetChip_ByCompNoRp GetChip_ByCompNo(GetChip_ByCompNoRt pRt) {
            GetChip_ByCompNoRp _rtn = new GetChip_ByCompNoRp();

            string _msg = String.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rtn.wLst = _info.GetChip_ByCompNo(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetOutLineSettleItemSetRp GetOutLineSettleItemSet(GetOutLineSettleItemSetRt pRt) {
            GetOutLineSettleItemSetRp _rp = new GetOutLineSettleItemSetRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetOutLineSettleItemSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranMthForOpenTranRequestRp GetSettleTranMthForOpenTranRequest(GetSettleTranMthForOpenTranRequestRt pRt) {
            GetSettleTranMthForOpenTranRequestRp _rp = new GetSettleTranMthForOpenTranRequestRp();
            string _msg = string.Empty;
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranMthForOpenTranRequest(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranComplex_HKDRp GetSettleTranComplexLst_HKD(GetSettleTranComplexRt pRt) {
            GetSettleTranComplex_HKDRp _rp = new GetSettleTranComplex_HKDRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleTranComplexLst_HKD(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleInstant_ChipTranGuidRp GetSettleInstant_ChipTranGuid(GetSettleInstant_ChipTranGuidRt pRt) {
            GetSettleInstant_ChipTranGuidRp _rp = new GetSettleInstant_ChipTranGuidRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetSettleInstant_ChipTranGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentWynnPointSpecialSetLstRp GetAgentWynnPointSpecialSetLst(GetAgentWynnPointSpecialSetLstRt pRt) {
            GetAgentWynnPointSpecialSetLstRp _rp = new GetAgentWynnPointSpecialSetLstRp();

            try {
                SettlementInfo _info = new SettlementInfo();

                _rp.wAWPoint_SpecialSetLst = _info.GetAgentWynnPointSpecialSetLst(pRt);
                _rp.wRecordCount = _rp.wAWPoint_SpecialSetLst.Count;
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wAWPoint_SpecialSetLst = null;
            }
            return _rp;
        }



        public SetProcessAgentWynnPointSpecialSetRp SetProcessAgentWynnPointSpecialSet(SetProcessAgentWynnPointSpecialSetRt pRt) {
            string _pErrMsg = String.Empty;
            int? _pErrCode = default(int);
            SetProcessAgentWynnPointSpecialSetRp _rp = new SetProcessAgentWynnPointSpecialSetRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wSetResult = _info.SetProcessAgentWynnPointSpecialSet(pRt, ref _pErrCode, ref _pErrMsg);
                _rp.msg = string.IsNullOrEmpty(_pErrMsg) ? "OK" : _pErrMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wSetResult = null;
            }
            return _rp;
        }

        public GetAgentWynnPointSpecialSetByRowIDRp GetAgentWynnPointSpecialSetByRowID(GetAgentWynnPointSpecialSetByRowIDRt pRt) {
            GetAgentWynnPointSpecialSetByRowIDRp _rp = new GetAgentWynnPointSpecialSetByRowIDRp();
            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wAWPonitSpecialSetByRowID = _info.GetAgentWynnPointSpecialSetByRowIDRp(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wAWPonitSpecialSetByRowID = null;
            }
            return _rp;
        }

        public GetWynnPointByAgentRp GetWynnPointByAgent(GetWynnPointByAgentRt pRt) {
            GetWynnPointByAgentRp _rp = new GetWynnPointByAgentRp();
            string _msg = String.Empty;

            try {
                SettlementInfo _info = new SettlementInfo();
                _rp.wLst = _info.GetWynnPointByAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
    }


}