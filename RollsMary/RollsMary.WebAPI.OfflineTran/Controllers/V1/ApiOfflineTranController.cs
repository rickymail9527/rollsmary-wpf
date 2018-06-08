using RollsMary.Data.DataContext.OfflineTranDataContext;
using RollsMary.Data.Infos.OfflineTran;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.OfflineTran.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.OfflineTran.Controllers.V1 {
    public class ApiOfflineTranController : ApiController {
        OfflineTranInfo _offlineTranInfo = new OfflineTranInfo();

        [HttpPost]
        public List<GetOfflineTranLstResult> GetOfflineTranLst(GetOfflineTranLstRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: row_id : {2}, comp_no : {3}";
            List<GetOfflineTranLstResult> _rtn = new List<GetOfflineTranLstResult>();

            bool _isSuccess = true;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.row_id == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: row_id; ";
                }

                if (pRt.comp_no == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: comp_no; ";
                }

                if (_isSuccess) {
                    _rtn = _offlineTranInfo.GetOfflineTranLst(pRt.row_id, pRt.comp_no);
                }
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.row_id == null ? "--" : pRt.row_id.ToString(), pRt.comp_no == null ? "--" : pRt.comp_no.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--", "--"));
            return _rtn;
        }

        [HttpPost]
        public List<GetOfflineTranBatchLstResult> GetOfflineTranBatchLst(GetOfflineTranBatchLstRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: row_id : {2}";
            List<GetOfflineTranBatchLstResult> _rtn = new List<GetOfflineTranBatchLstResult>();

            bool _isSuccess = true;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.row_id == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: row_id; ";
                }

                if (_isSuccess) {
                    _rtn = _offlineTranInfo.GetOfflineTranBatchLst(pRt.row_id);
                }
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANBATCHLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.row_id == null ? "--" : pRt.row_id.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANBATCHLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--"));
            return _rtn;
        }

        [HttpPost]
        public string SetOnline(SetOnlineRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: comp_no : {2}, start_sync_datetime : {3}, last_sync_datetime : {4}";

            bool _isSuccess = true;
            int? _errCode = 0;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.comp_no == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: comp_no; ";
                }

                if (pRt.start_sync_datetime == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: start_sync_datetime; ";
                }

                if (pRt.last_sync_datetime == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: last_sync_datetime; ";
                }

                if (_isSuccess) {
                    _offlineTranInfo.SetOnline(pRt.comp_no, pRt.start_sync_datetime, pRt.last_sync_datetime, ref _errCode, ref _errorMsg);

                    if (_errCode > 0) {
                        throw new Exception(_errorMsg);
                    }
                }
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_SETONLINE", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.comp_no == null ? "--" : pRt.comp_no.ToString(), pRt.start_sync_datetime == null ? "--" : pRt.start_sync_datetime.ToString(), pRt.last_sync_datetime == null ? "--" : pRt.last_sync_datetime.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_SETONLINE", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--", "--", "--"));
            return _errorMsg;
        }

        [HttpPost]
        public List<GetOfflineOALstResult> GetOfflineOALst(GetOfflineOALstRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: row_id : {2}, batch_id : {3}, upd_dt : {4}";
            List<GetOfflineOALstResult> _rtn = new List<GetOfflineOALstResult>();

            bool _isSuccess = true;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.row_id == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: row_id; ";
                }

                if (pRt.batch_id == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: batch_id; ";
                }

                if (pRt.upd_dt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameer: upd_dt";
                }

                if (_isSuccess) {
                    _rtn = _offlineTranInfo.GetOfflineOALst(pRt.row_id, pRt.batch_id, 'O', pRt.upd_dt, ref _errorMsg);

                    if (!string.IsNullOrEmpty(_errorMsg)) {
                        throw new Exception(_errorMsg);
                    }
                }
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }


            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINEOALST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.row_id == null ? "--" : pRt.row_id.ToString(), pRt.batch_id == null ? "--" : pRt.batch_id.ToString(), pRt.upd_dt == null ? "--" : pRt.upd_dt.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINEOALST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--", "--", "--"));
            return _rtn;
        }

        [HttpPost]
        public List<GetOfflineTranDtlMappingLstResult> GetOfflineTranDtlMappingLst(GetOfflineTranDtlMappingLstRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: row_id : {2}";
            List<GetOfflineTranDtlMappingLstResult> _rtn = new List<GetOfflineTranDtlMappingLstResult>();

            bool _isSuccess = true;
            bool _isValid = true;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _isValid = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.row_id == null) {
                    _isSuccess = false;
                    _isValid = false;
                    _errorMsg = "Missing parameter: row_id; ";
                }

                if (pRt.comp_no == null) {
                    _isSuccess = false;
                    _isValid = false;
                    _errorMsg = "Missing parameter: comp_no; ";
                }

                _rtn = _offlineTranInfo.GetOfflineTranDtlMappingLst(pRt.row_id, pRt.comp_no);
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANDTLMAPPINGLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.row_id == null ? "--" : pRt.row_id.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_GETOFFLINETRANDTLMAPPINGLST", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--"));
            return _rtn;
        }

        [HttpPost]
        public string ClearRollsMary_Offline(ClearRollsMary_OfflineRt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: comp_no : {2}";

            bool _isSuccess = true;
            int? _errCode = 0;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.comp_no == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: comp_no; ";
                }

                if (_isSuccess) {
                    _offlineTranInfo.ClearRollsMary_Offline(pRt.comp_no, ref _errCode, ref _errorMsg);

                    if (_errCode > 0) {
                        throw new Exception(_errorMsg);
                    }
                }
            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_CLEARROLLSMARY_OFFLINE", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.comp_no == null ? "--" : pRt.comp_no.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_CLEARROLLSMARY_OFFLINE", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--"));
            return _errorMsg;
        }

        [HttpPost]
        public string SetFailedOA(SetFailedOARt pRt) {
            string __logStringFormat = "Result:{0} {1}, Parameters: failed_oa_list_str : {2}, batch_id : {3}, comp_no : {4}, failed_datetime : {5}";

            bool _isSuccess = true;
            int? _errCode = 0;
            string _errorMsg = string.Empty;

            try {
                if (pRt == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter;";
                }

                if (pRt.failed_oa_list_str == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: failed_oa_list_str; ";
                }


                if (pRt.batch_id == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: batch_id; ";
                }

                if (pRt.comp_no == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameter: comp_no; ";
                }

                if (pRt.failed_datetime == null) {
                    _isSuccess = false;
                    _errorMsg = "Missing parameer: failed_datetime";
                }

                if (_isSuccess) {
                    _offlineTranInfo.SetFailedOA(pRt.failed_oa_list_str, pRt.comp_no, pRt.batch_id, pRt.failed_datetime, ref _errCode, ref _errorMsg);

                    if (_errCode > 0) {
                        throw new Exception(_errorMsg);
                    }
                }

            } catch (Exception _ex) {
                _isSuccess = false;
                _errorMsg = _ex.Message;
            }

            if (pRt != null)
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_SETFAILEDOA", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, pRt.failed_oa_list_str == null ? "--" : pRt.failed_oa_list_str, pRt.batch_id == null ? "--" : pRt.batch_id.ToString(), pRt.comp_no == null ? "--" : pRt.comp_no.ToString(), pRt.failed_datetime == null ? "--" : pRt.failed_datetime.ToString()));
            else
                SetUserEnquiryLog(UserEnquiryType.USER, "APIOFFLINETRAN_SETFAILEDOA", "VIEW", string.Format(__logStringFormat, _isSuccess ? "01" : "02", _errorMsg, "--", "--", "--", "--"));

            return _errorMsg;
        }

        #region Api Log
        public void SetUserEnquiryLog(UserEnquiryType pUserEnquiryType, string pPageName, string pActionType, string pActionDesc) {
            string pMsg = string.Empty;
            int? pErrCode = 0;

            try {
                List<SetUserEnquiryLogResult> _rtn = _offlineTranInfo.SetUserEnquiryLog(new List<Share.Models.UserEnquiryLogModel>() {
                    new Share.Models.UserEnquiryLogModel() {
                        wRecordType = pUserEnquiryType.ToString()
                        ,wComputerName = Share.Global.LoginInfo.wMachineName
                        ,wAgentCodeIn =  ""
                        ,wPage = "APIOFFLINETRAN"
                        ,wPageName = pPageName
                        ,wAction = pActionType
                        ,wImgType = ""
                        ,wCompNo = Share.Global.LoginInfo.wCompMainNo
                        ,wUserRID = 0
                        ,wDateTime = DateTime.UtcNow.AddHours(8)
                        ,wMacAddress = Share.Global.SysInfo.MacAddress
                        ,wActionDesc = pActionDesc
                    }
                }.ToList(), 'I', Share.Global.LoginInfo.wCompMainNo, "", ref pErrCode, ref pMsg);

            } catch (Exception ex) {
                throw ex;
            }
        }
        #endregion
    }
}