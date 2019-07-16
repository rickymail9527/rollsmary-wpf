using RollsMary.SysRetryProcess.DataContext;
using RollsMary.SysRetryProcess.Helper;
using RollsMary.Data;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Linq;
using AcsFabric.Data.Helper;

namespace RollsMary.SysRetryProcess {
    public partial class ApiProcess {
        public void SetPlaceQuitRollTran(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;

            string pMessage = string.Empty;
            string pMsg = string.Empty;

            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                string _pXmlStr = string.IsNullOrEmpty(_dic["_pXmlStr"].ToString()) ? "<DataSet></DataSet>" : _dic["_pXmlStr"].ToString();
                string pRollTranTranNo = _dic.ContainsKey("pRollTranTranNo") ? _dic["pRollTranTranNo"].ToString() : "";
                int? _mainCompNo = ApiUtil.StringToInt(_dic["bMainCompNo"]);
                int? _compNo = ApiUtil.StringToInt(_dic["pCompNo"]);
                decimal? _custWinLoss = ApiUtil.StringToDecimal(_dic["pCustWinLoss"]);
                long _updBy = long.Parse(_dic["pUpdBy"].ToString());

                Data.WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt _valueRt = new Data.WS_OPDB.OPDB_GetValue_SetPlaceQuitRollTranRt() {
                    pXML = Transform.ToXmlElement(XElement.Parse(_pXmlStr)),
                    bMainCompNo = _mainCompNo,
                    pCompNo = _compNo,
                    pCustWinLoss = _custWinLoss,
                    pUpdBy = _updBy,
                    bActionType = 'U'
                };

                __info.OPDB_GetValue_SetPlaceQuitRollTran(_valueRt, ref pMsg);
                if (pMsg == "OK")
                    _sysRetryProcess.wStatus = 'C';
                else
                    _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                _sysRetryProcess.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                WriteEventLog(LogSourceType.Error, "Enhandled Exception: [" + _sysRetryProcess.wProcessName + "]" + _sysRetryProcess.wResponse + ex.Message + Environment.NewLine + ex.StackTrace);
            }
            __info.UpdateSysRetryProcess(_sysRetryProcess);
        }

        public void ERollTranRecordInsertXML(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;

            int? _errCode = 0;
            string _msg = string.Empty;
            string _str = string.Empty;
            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                string _vwRollTranDtlXML = string.IsNullOrEmpty(_dic["pVwRollTranDtlXML"].ToString()) ? "<DataSet></DataSet>" : _dic["pVwRollTranDtlXML"].ToString();
                string _tranNo = _dic["pTranNo"].ToString();
                string _refNoOperate = _dic["pRefNoOperate"].ToString();
                int? _newTran = ApiUtil.StringToInt(_dic["pNewTran"].ToString());
                long? _rollTranDtlRID = _dic.ContainsKey("pRollTranDtlRID") ? long.Parse(_dic["pRollTranDtlRID"].ToString()) : 0;
                int? _rowCompNo = ApiUtil.StringToInt(_dic["pRowCompNo"]);

                if (!string.IsNullOrEmpty(_refNoOperate)) {
                    //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                    List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
                        list = __info.OPDB_GetValue_eRollTranRecordInsertXML(new Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                            pRefNoOperate = _refNoOperate,
                            pTranNo = _tranNo
                        }, ref _msg);
                    if (_msg == "OK") {
                        _str = ApiUtil.ToXML<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list).InnerXml;
                    }
                }

                if (string.IsNullOrEmpty(_msg) || _msg == "OK") {
                    __info.ERollTranRecordInsertXML_OP_SysRetryProcess(XElement.Parse(_vwRollTranDtlXML), XElement.Parse(_str), _rollTranDtlRID, _newTran, _rowCompNo, ref _errCode, ref _msg);
                }
                
                if (AcsUtils.IsOutputMessageOK(_msg, _errCode))
                    _sysRetryProcess.wStatus = 'C';
                else
                    _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                _sysRetryProcess.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                WriteEventLog(LogSourceType.Error, "Enhandled Exception: [" + _sysRetryProcess.wProcessName + "]" + _sysRetryProcess.wResponse + ex.Message + Environment.NewLine + ex.StackTrace);
            }
            __info.UpdateSysRetryProcess(_sysRetryProcess);
        }

        public void SetRollingTranDtl(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;

            int? _errCode = 0;
            string _msg = string.Empty;
            string _str = string.Empty;

            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                string _tranNo = _dic["pTranNo"].ToString();
                string _refNoOperate = _dic["pRefNoOperate"].ToString();
                string _vwRollTranDtlXML = string.IsNullOrEmpty(_dic["pVwRollTranDtlXML"].ToString()) ? "<DataSet></DataSet>" : _dic["pVwRollTranDtlXML"].ToString();
                int? _newTran = ApiUtil.StringToInt(_dic["pNewTran"].ToString());
                long? _rollTranDtlRID = _dic.ContainsKey("pRollTranDtlRID") ? long.Parse(_dic["pRollTranDtlRID"].ToString()) : 0;
                int? _rowCompNo = ApiUtil.StringToInt(_dic["pRowCompNo"]);

                if (!string.IsNullOrEmpty(_refNoOperate)) {
                    //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                    List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult> list = new List<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>();
                    list = __info.OPDB_GetValue_eRollTranRecordInsertXML(new Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLRt() {
                        pRefNoOperate = _refNoOperate,
                        pTranNo = _tranNo
                    }, ref _msg);
                    if (_msg == "OK") {
                        _str = ApiUtil.ToXML<Data.WS_OPDB.OPDB_GetValue_eRollTranRecordInsertXMLResult>(list).InnerXml;
                    }
                }

                if (string.IsNullOrEmpty(_msg) || _msg == "OK") {
                    __info.ERollTranRecordInsertXML_OP_SysRetryProcess(XElement.Parse(_vwRollTranDtlXML), XElement.Parse(_str), _rollTranDtlRID, _newTran, _rowCompNo, ref _errCode, ref _msg);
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

        public void BindingOperateRefNo(object data) {
            var _sysRetryProcess = data as GetSysRetryProcessResult;

            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                Dictionary<string, object> _dic = ApiUtil.Decrpt_And_Convert(_sysRetryProcess.wPostData);
                //string _spName = _dic["pSpName"].ToString();
                //string _rollTranNo = _dic["pRollTranNo"].ToString();
                long? _rollTranDtlRID = _dic.ContainsKey("pRollTranDtlRID") ? long.Parse(_dic["pRollTranDtlRID"].ToString()) : 0;
                string _refNoOperate = _dic["pRefNoOperate"].ToString();
                long _updBy = _dic.ContainsKey("pUpdBy") ? long.Parse(_dic["pUpdBy"].ToString()) : 0;

                if (!string.IsNullOrEmpty(_refNoOperate)) {
                    //這裡加try..catch的原因是因為調用RollMary_Operate的時候出問題需要handle，然後繼續處理
                    List<Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoResult> _list = new List<Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoResult>();
                    _list = __info.OPDB_GetValue_BindingOperateRefNo(new Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoRt() {
                        pRefNoOperate = _refNoOperate
                    }, ref _msg);

                    if (_msg == "OK" && _list != null && _list.Count > 0) {
                        Data.WS_OPDB.OPDB_GetValue_BindingOperateRefNoResult _OperateTranDtlResult = _list.FirstOrDefault();
                        __info.BindingOperateRefNo_OP_SysRetryProcess(_rollTranDtlRID, _OperateTranDtlResult.RowID, _refNoOperate, _updBy, ref _errCode, ref _msg);

                    }
                }

                if (string.IsNullOrEmpty(_msg) || _msg == "OK") //因為不知道為什麼debug不了AcsUtils.IsOutputMessageOK
                    _sysRetryProcess.wStatus = 'C';
                else
                    _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                _sysRetryProcess.wUpdDt = DateTime.UtcNow.AddHours(8);
            } catch (Exception ex) {
                _sysRetryProcess.wFailCnt = _sysRetryProcess.wFailCnt + 1;
                WriteEventLog(LogSourceType.Error, "Enhandled Exception: [" + _sysRetryProcess.wProcessName + "]" + _sysRetryProcess.wResponse + ex.Message + Environment.NewLine + ex.StackTrace);
            }
            __info.UpdateSysRetryProcess(_sysRetryProcess);
        }
    }
}
