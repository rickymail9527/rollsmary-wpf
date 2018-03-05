using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.EMI.Models;

using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Data.RequestModels.WebApi;
using Newtonsoft.Json;
using System.Linq;
using System.Xml.Linq;
using AcsFabric.Data.Helper;

namespace RollsMary.WebAPIEMI.Controllers.V1 {

    public class ApiEMIController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        //private int? __errNo = 0;

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //    1.1 Get User Balance
        [HttpPost]
        public EMI_GetAvailabelBal GetAvailableBalByCardNo(EMI_GetAvailableBalRt _rt) {
            EMI_GetAvailabelBal _rtn = new EMI_GetAvailabelBal();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {
                    if (string.IsNullOrWhiteSpace(_rt.pCardNo)) {
                        _rtn.wMsgNo = 1;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: CardNo;";
                        _isValid = false;
                    }
                } else if (_rt == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    EMI_GetAvailableBalByCardNoResult _result = _webApiInfo.EMI_GetAvailableBalByCardNo(_rt, ref __errMsg);
                    if (_result == null) {
                        _rtn.wMsgNo = 3;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "User Not Found;";
                        _isValid = false;
                    } else {

                        _rtn.wCardNo = _result.wCardNo;
                        _rtn.wCapitalBal = 0; // _result.wCapitalBal;
                        _rtn.wChipBal = _result.wChipBal;
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = 0;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //    1.2 Perform Expense
        [HttpPost]
        public EMI_SetUsrChipTranWithdraw PerformExpense(EMI_SetUsrChipTranWithdrawRt _rt) {
            EMI_SetUsrChipTranWithdraw _rtn = new EMI_SetUsrChipTranWithdraw();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {
                    if (string.IsNullOrWhiteSpace(_rt.pCardNo)) {
                        _rtn.wMsgNo = 1;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: CardNo;";
                        _isValid = false;
                    } else if (_rt.pAmount == 0) {
                        _rtn.wMsgNo = 2;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Amount;";
                        _isValid = false;
                    } else if (string.IsNullOrWhiteSpace(_rt.pCurrCode)) {
                        _rtn.wMsgNo = 3;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: CurrCode;";
                        _isValid = false;
                    }
                } else if (_rt == null) {
                    _rtn.wMsgNo = 4;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    int? _errCode = 0;
                    EMI_SetUsrChipTranWithdrawResult _result = _webApiInfo.EMI_SetUsrChipTranWithdraw(_rt, ref _errCode, ref __errMsg);
                    //if (_result == null) {
                    //    _rtn.wMsgNo = 99;
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += "User Not Found;";
                    //    _isValid = false;
                    //}
                    if (__errMsg != "") {
                        _rtn.wMsgNo = _errCode ?? 99;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                        _isValid = false;
                    } else {
                        _rtn.wMsgNo = _errCode ?? 0;
                        _rtn.wAcsId = _result.RowID;
                        _rtn.wSuccess = true;                       
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        //    1.3 Reverse Expense
        [HttpPost]
        public EMI_SetUsrChipRollBack ReverseExpense(EMI_SetUsrChipRollBackRt _rt) {
            EMI_SetUsrChipRollBack _rtn = new EMI_SetUsrChipRollBack();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rt != null) {
                    if (string.IsNullOrWhiteSpace(_rt.pTxToken)) {
                        _rtn.wMsgNo = 1;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: TxToken;";
                        _isValid = false;
                    }
                } else if (_rt == null) {
                    _rtn.wMsgNo = 4;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {

                    EMI_SetUsrChipRollBackResult _result = _webApiInfo.EMI_SetUsrChipRollBack(_rt, ref __errMsg);
                    //if (_result == null) {
                    //    _rtn.wMsgNo = 99;
                    //    _rtn.wSuccess = false;
                    //    _rtn.wMsg += "User Not Found;";
                    //    _isValid = false;
                    //}
                    if (__errMsg != "") {
                        _rtn.wMsgNo = 99;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                        _isValid = false;
                    } else {
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = 0;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
    }
}
