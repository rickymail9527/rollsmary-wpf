using RollsMary.Data;
using RollsMary.Share;
using RollsMary.SysRetryProcess.DataContext;
using RollsMary.SysRetryProcess.Helper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.SysRetryProcess {
    public partial class ApiProcess {
        public void OP_SetExt_EOperateSettleProcess(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;
            int? _errCode = 0;
            string _msg = string.Empty;

            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                if (_dic != null) {
                    decimal? _custRealWinLossHKD = ApiUtil.StringToDecimal(_dic["pCustRealWinLossHKD"]);
                    DateTime? _settleDate = ApiUtil.StringToDateTime(_dic["pSettleDate"].ToString());
                    string _operateRefNo = string.IsNullOrEmpty(_dic["pOpearateRefNo"].ToString()) ? null : _dic["pOpearateRefNo"].ToString();
                    int? _markerDays = ApiUtil.StringToInt(_dic["pMarkerDays"]);

                    Data.WS_OP.OP_SetExt_EOperateSettleProcessRt _setExtRt = new Data.WS_OP.OP_SetExt_EOperateSettleProcessRt();
                    _setExtRt.pCustRealWinLossHKD = _custRealWinLossHKD;
                    _setExtRt.pSettleDate = _settleDate;
                    _setExtRt.pOpearateRefNo = _operateRefNo;
                    _setExtRt.pMarkerDays = _markerDays;

                    __info.OP_SetExt_EOperateSettleProcess(_setExtRt, ref _errCode, ref _msg);
                }

                if (AcsUtils.IsOutputMessageOK(_msg, _errCode)) {
                    _sysRetryProcess.wStatus = 'C';
                } else {
                    _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                }
                _sysRetryProcess.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                WriteEventLog(LogSourceType.Error, "Enhandled Exception: [" + _sysRetryProcess.wProcessName + "]" + _sysRetryProcess.wResponse + ex.Message + Environment.NewLine + ex.StackTrace);
            }
            __info.UpdateSysRetryProcess(_sysRetryProcess);
        }

        public void OP_SetExt_EOPTranDtlSection(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;
            string _msg = string.Empty;

            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                if (_dic != null) {
                    string _pRefNo = string.IsNullOrEmpty(_dic["pRefNo"].ToString()) ? null : _dic["pRefNo"].ToString();
                    int? _pMainCompNo = ApiUtil.StringToInt(_dic["pMainCompNo"].ToString());
                    List<OPDB_GetOPTranDtlSection_ByRefNoResult> _list = __info.OPDB_GetOPTranDtlSection_ByRefNo(_pRefNo, ref _msg);
                    if (_msg == "OK") {
                        Data.WS_OP.OP_SetExt_EOPTranDtlSectionRt _setExtRt = new Data.WS_OP.OP_SetExt_EOPTranDtlSectionRt();
                        _setExtRt.pLst = _list.Select(s => s.CastWithPropertyNames<Data.WS_OP.OP_SetExt_EOPTranDtlSectionResult>()).ToArray();
                        _setExtRt.bMainCompNo = _pMainCompNo;

                        __info.OP_SetExt_EOPTranDtlSection(_setExtRt, ref _msg);
                    }
                }

                if (_msg == "OK") {
                    _sysRetryProcess.wStatus = 'C';
                } else {
                    _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                }
                _sysRetryProcess.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                WriteEventLog(LogSourceType.Error, "Enhandled Exception: [" + _sysRetryProcess.wProcessName + "]" + _sysRetryProcess.wResponse + ex.Message + Environment.NewLine + ex.StackTrace);
            }
            __info.UpdateSysRetryProcess(_sysRetryProcess);
        }
    }
}
