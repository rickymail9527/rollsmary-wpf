using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.BPlay;
using RollsMary.Data.RequestModels.BPlay;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.BPlay;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "BPlayService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select BPlayService.svc or BPlayService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class BPlayService : IBPlayService {

        //Get
        public GetBPlaySetRp GetBPlaySet(GetBPlaySetRt pRt) {
            GetBPlaySetRp _rp = new GetBPlaySetRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlaySet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranDtlRp GetBPlayTranDtl(GetBPlayTranDtlRt pRt) {
            GetBPlayTranDtlRp _rp = new GetBPlayTranDtlRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranAgentRp GetBPlayTranAgent(GetBPlayRt pRt) {
            GetBPlayTranAgentRp _rp = new GetBPlayTranAgentRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_BPlayRp GetCapitalTran_BPlay(GetBPlayRt pRt) {
            GetCapitalTran_BPlayRp _rp = new GetCapitalTran_BPlayRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetCapitalTran_BPlay(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTran_BPlayRp GetIOUTran_BPlay(GetBPlayRt pRt) {
            GetIOUTran_BPlayRp _rp = new GetIOUTran_BPlayRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetIOUTran_BPlay(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranSettleRp GetBPlayTranSettle(GetBPlayRt pRt) {
            GetBPlayTranSettleRp _rp = new GetBPlayTranSettleRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranSettle(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranDtlInOutRp GetBPlayTranDtlInOut(GetBPlayRt pRt) {
            GetBPlayTranDtlInOutRp _rp = new GetBPlayTranDtlInOutRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranDtlInOut(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rp = new GetBPlayCommRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayComm(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentBalRp GetAgentBal(GetAgentBal_BPlay pRt) {
            GetAgentBalRp _rp = new GetAgentBalRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetAgentBal(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRptBPlayConfirmSheetRp GetRptBPlayConfirmSheet(GetRptBPlayConfirmSheetRt pRt) {
            var _rp = new GetRptBPlayConfirmSheetRp();
            string _msg = String.Empty;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetRptBPlayConfirmSheet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTran_BPlayRp GetRollTran_BPlay(GetBPlayRt pRt) {
            GetRollTran_BPlayRp _rp = new GetRollTran_BPlayRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetRollTran_BPlay(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTransferAllTran_BPlayRp GetTransferAllTran_BPlay(GetTransferAllTran_BPlayRt pRt) {
            GetTransferAllTran_BPlayRp _rp = new GetTransferAllTran_BPlayRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetTransferAllTran_BPlay(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayIOURowIDRp GetBPlayIOURowID(GetBPlayIOURowIDRt pRt) {
            GetBPlayIOURowIDRp _rp = new GetBPlayIOURowIDRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayIOURowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //Set
        public SetBPlaySetRp SetBPlaySet(SetBPlaySetRt pRt) {
            SetBPlaySetRp _rp = new SetBPlaySetRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.SetBPlaySet(pRt, ref _ErrCode, ref _msg);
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

        public SetBPlayRp SetBPlay(SetBPlayRt pRt) {
            SetBPlayRp _rp = new SetBPlayRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.SetBPlay(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;


                _info.SetTelebetTranPlayTypeInfo_Base(pRt.pBPlayModelExtend, "BPLAY", _rp.wLst.First().BPlayRefNo, pRt.bMainCompNo, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetBPlaySettleRp SetBPlaySettle(SetBPlaySettleRt pRt) {
            SetBPlaySettleRp _rp = new SetBPlaySettleRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.SetBPlaySettle(pRt, ref _ErrCode, ref _msg);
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

        public SetBPlayExchangeRp SetBPlayExchange(SetBPlayExchangeRt pRt) {
            SetBPlayExchangeRp _rp = new SetBPlayExchangeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.SetBPlayExchange(pRt, ref _ErrCode, ref _msg, ref pRt.pGuid, ref pRt.pIsRtnTable, ref pRt.pRtnTable);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
                _rp.pGuid = pRt.pGuid;
                _rp.pIsRtnTable = pRt.pIsRtnTable;
                _rp.pRtnTable = pRt.pRtnTable;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rp = new GetTelebetTranDtlRp();

            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetTelebetTranDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt) {
            SetTelebetTranDtlRp _rp = new SetTelebetTranDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wData = _info.SetTelebetTranDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public GetBPlaySettleItemSetRp GetBPlaySettleItemSet(GetBPlaySettleItemSetRt pRt) {
            GetBPlaySettleItemSetRp _rp = new GetBPlaySettleItemSetRp();
            string _msg = string.Empty;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlaySettleItemSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string SetBPlaySettleItemSet(SetBPlaySettleItemSetRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rtn = _info.SetBPlaySettleItemSet(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetChipRp GetChip(GetChipRt pRt) {
            GetChipRp _rp = new GetChipRp();
            string _msg = string.Empty;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetChip(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentByCodeRp GetAgentByCode(GetAgentByCodeRt pRt) {
            GetAgentByCodeRp _rp = new GetAgentByCodeRp();
            string _msg = string.Empty;
            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetAgentByCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Source ?? "") + (_msg ?? "");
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BPlayService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BPlayService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BPlayService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetBPlayTranCommRateHistoryRp GetBPlayTranCommRateHistory(GetBPlayTranCommRateHistoryRt pRt) {
            GetBPlayTranCommRateHistoryRp _rp = new GetBPlayTranCommRateHistoryRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranCommRateHistory(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayTranCommRateHistoryLstRp GetBPlayTranCommRateHistoryLst(GetBPlayTranCommRateHistoryLstRt pRt) {
            GetBPlayTranCommRateHistoryLstRp _rp = new GetBPlayTranCommRateHistoryLstRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayTranCommRateHistoryLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetBPlayTranCommRateHistoryRp SetBPlayTranCommRateHistory(SetBPlayTranCommRateHistoryRt pRt) {
            SetBPlayTranCommRateHistoryRp _rp = new SetBPlayTranCommRateHistoryRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.SetBPlayTranCommRateHistory(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBPlayAgentProfileExtRp GetBPlayAgentProfileExt(GetBPlayAgentProfileExtRt pRt) {
            GetBPlayAgentProfileExtRp _rp = new GetBPlayAgentProfileExtRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.GetBPlayAgentProfileExt(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckCanBPlayMaxRatioRp CheckCanBPlayMaxRatio(CheckCanBPlayMaxRatioRt pRt) {
            CheckCanBPlayMaxRatioRp _rp = new CheckCanBPlayMaxRatioRp();
            string _msg = String.Empty;

            try {
                BPlayInfo _info = new BPlayInfo();
                _rp.wLst = _info.CheckCanBPlayMaxRatio(pRt, ref _msg).ToList();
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