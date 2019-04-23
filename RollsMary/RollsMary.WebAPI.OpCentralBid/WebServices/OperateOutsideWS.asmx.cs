using Newtonsoft.Json;
using RollsMary.Share.Models;
using RollsMary.WebAPI.OpCentralBid.Helpers;
//using RollsMary.Data.Helpers;
//using RollsMary.Share.Models;
using RollsMary.WebAPI.OpCentralBid.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Script.Services;
using System.Web.Services;

namespace RollsMary.WebAPI.OpCentralBid.WebServices {
    /// <summary>
    /// Summary description for OperateOutsideWS
    /// 這個是RollsMary_Operate call RollsMary_Operate_Central
    /// 暫時新版不需要call
    /// </summary>
    [WebService(Namespace = "http://tempuri.org/")]
    [WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
    [ScriptService]
    [System.ComponentModel.ToolboxItem(false)]
    // To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line. 
    // [System.Web.Script.Services.ScriptService]
    public class OperateOutsideWS : System.Web.Services.WebService {
        public string __apiFrom = "Outside";

        public OperateOutsideWS() {
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg NewOrEditGame(string pRefNoOutside, int pSeqNo, string pAgentCode, string pAgentName, string pGameSiteName, decimal pGameSiteTax, string pTableName,
            string pPlayType, string pCommType, decimal pCommRate, decimal pCompCommRate, string pIsAllowSubmitRatio,
            decimal pCapitalAmt, string pCapitalCurrCode, decimal pCapitalFxRate, decimal pCapitalFxRateDiv, decimal pCapitalToCompFxRate, decimal pCapitalToCompFxRateDiv,
            decimal pCustAmt, string pCustCurrCode, decimal pCustFxRate, decimal pCustFxRateDiv, decimal pCustToCompFxRate, decimal pCustToCompFxRateDiv,
            decimal pMultiplyOutside, decimal pMultiply, string pRemark, string pOpCompGroup, string pFromCompGroup, string pCompListJson, string pCustHisLst,
            string pGunterID, string pGunterLogin, string pGunterPassword) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpNewOrEditGameModel _api = new ApiWsOpNewOrEditGameModel();

            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                List<WsOperateTranCompModel> _compLst = JsonConvert.DeserializeObject<List<WsOperateTranCompModel>>(pCompListJson);
                List<WsOperateTranCustHisModel> _custHisLst = JsonConvert.DeserializeObject<List<WsOperateTranCustHisModel>>(pCustHisLst);
                _api = new ApiWsOpNewOrEditGameModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pAgentCode = pAgentCode,
                    pAgentName = pAgentName,
                    pGameSiteName = pGameSiteName,
                    pGameSiteTax = pGameSiteTax,
                    pTableName = pTableName,
                    pPlayType = pPlayType,
                    pCommType = pCommType,
                    pCommRate = pCommRate,
                    pCompCommRate = pCompCommRate,
                    pCapitalAmt = pCapitalAmt,
                    pCapitalCurrCode = pCapitalCurrCode,
                    pCapitalFxRate = pCapitalFxRate,
                    pCapitalFxRateDiv = pCapitalFxRateDiv,
                    pCapitalToCompFxRate = pCapitalToCompFxRate,
                    pCapitalToCompFxRateDiv = pCapitalToCompFxRateDiv,
                    pCustAmt = pCustAmt,
                    pCustCurrCode = pCustCurrCode,
                    pCustFxRate = pCustFxRate,
                    pCustFxRateDiv = pCustFxRateDiv,
                    pCustToCompFxRate = pCustToCompFxRate,
                    pCustToCompFxRateDiv = pCustToCompFxRateDiv,
                    pMultiplyOutside = pMultiplyOutside,
                    pMultiply = pMultiply,
                    pRemark = pRemark,
                    pOpCompGroup = pOpCompGroup,
                    pFromCompGroup = pFromCompGroup,
                    pCompLst = _compLst,
                    pCustHisLst = _custHisLst,
                    pIsAllowSubmitRatio = pIsAllowSubmitRatio,
                    pApiFrom = __apiFrom,
                    pGunterID = pGunterID,
                    pGunterLogin = pGunterLogin,
                    pGunterPassword = pGunterPassword
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_NewOrEditGame.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, pRefNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //NewOrEditGame
                _rtn = (new OperateOutsideDS()).NewOrEditGame(pRefNoOutside, pSeqNo, pAgentCode, pAgentName, pGameSiteName, pGameSiteTax, pTableName,
                pPlayType, pCommType, pCommRate, pCompCommRate, pIsAllowSubmitRatio,
                pCapitalAmt, pCapitalCurrCode, pCapitalFxRate, pCapitalFxRateDiv, pCapitalToCompFxRate, pCapitalToCompFxRateDiv,
                pCustAmt, pCustCurrCode, pCustFxRate, pCustFxRateDiv, pCustToCompFxRate, pCustToCompFxRateDiv,
                pMultiplyOutside, pMultiply, pRemark, pOpCompGroup, pFromCompGroup, _compLst, _custHisLst, pGunterID, pGunterLogin, pGunterPassword);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);

            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _ex.Message);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg StartGame(string pRefNoOutside, int pSeqNo) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpStartGameModel _api = new ApiWsOpStartGameModel();
            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                //api
                _api = new ApiWsOpStartGameModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_StartGame.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //StartGame
                _rtn = (new OperateOutsideDS()).StartGame(pRefNoOutside, pSeqNo);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _ex.Message);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg CancelGame(string pRefNoOutside, int pSeqNo) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpCancelGameModel _api = new ApiWsOpCancelGameModel();
            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                //api
                _api = new ApiWsOpCancelGameModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_CancelGame.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //CancelGame
                _rtn = (new OperateOutsideDS()).CancelGame(pRefNoOutside, pSeqNo);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _ex.Message);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg AddCapital(string pRefNoOutside, int pSeqNo, decimal pAddCapitalAmt) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpAddCapitalModel _api = new ApiWsOpAddCapitalModel();
            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                //api
                _api = new ApiWsOpAddCapitalModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pAddCapitalAmt = pAddCapitalAmt,
                    pApiFrom = __apiFrom
                };

                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_AddCapital.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //AddCapital
                _rtn = (new OperateOutsideDS()).AddCapital(pRefNoOutside, pSeqNo, pAddCapitalAmt);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _ex.Message);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg CloseGame(string pRefNoOutside, int pSeqNo, decimal pRolling, decimal pWinLoss) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpCloseGameModel _api = new ApiWsOpCloseGameModel();
            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                //api
                _api = new ApiWsOpCloseGameModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pRolling = pRolling,
                    pWinLoss = pWinLoss,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_CloseGame.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //CloseGame
                _rtn = (new OperateOutsideDS()).CloseGame(pRefNoOutside, pSeqNo, pRolling, pWinLoss);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "Y", _ex.Message);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg ChangeAllowTranForBid(string pRefNoOutside, bool pIsAllow) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpChangeAllowTranForBidModel _api = new ApiWsOpChangeAllowTranForBidModel();
            try {
                //api
                _api = new ApiWsOpChangeAllowTranForBidModel() {
                    pRefNoOutside = pRefNoOutside,
                    pIsAllow = pIsAllow,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //ChangeAllowTranForBid
                _rtn = (new OperateOutsideDS()).ChangeAllowTranForBid(pRefNoOutside, pIsAllow);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            } catch (Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg PushNewTranForBid(string pGunterLogin,string pGunterPassword,string pGameSiteName,decimal pMultiplyPercentage,decimal pOccupiedPercentage) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpPushNewTranForBidModel _api = new ApiWsOpPushNewTranForBidModel();
            try {
                //api
                _api = new ApiWsOpPushNewTranForBidModel() {
                    pGunterLogin = pGunterLogin,
                    pGunterPassword = pGunterPassword,
                    pGameSiteName = pGameSiteName,
                    pMultiplyPercentage = pMultiplyPercentage,
                    pOccupiedPercentage = pOccupiedPercentage,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //PushNewTranForBid
                _rtn = (new OperateOutsideDS()).PushNewTranForBid(pGunterLogin, pGunterPassword, pGameSiteName, pMultiplyPercentage, pOccupiedPercentage);

                //log result
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            }catch(Exception _ex) {
                _rtn.wMsg = ErrLogUtil.GetExceptionMsg(_ex);
                ErrLogUtil.WriteEvtLog(_ex);
                SyncLogWsUtil.WriteWsOpResult(_api, _rtn);
            }
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void Dummy(WsOperateTranCompModel pComp, WsOperateTranCustHisModel pCustHis) {
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public Op_WsOpMsg Settlement(string pRefNoOutside,int pSeqNo,DateTime pSettleDate) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            ApiWsOpSettlementModel _api = new ApiWsOpSettlementModel();
            string _operateTranAction = "", _refNo = "", _refNoOutside = "", _jsonDataObj = "";
            try {
                //api
                _api = new ApiWsOpSettlementModel() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pSettleDate = pSettleDate,
                    pApiFrom = __apiFrom
                };
                //log
                SyncLogWsUtil.WriteWsOp(_api);

                //Write OperateTran action Log
                _jsonDataObj = JsonConvert.SerializeObject(_api);
                _operateTranAction = SyncLogUtil.OperateTranAction.Response_Settlement.ToString();
                _refNo = "";
                _refNoOutside = pRefNoOutside;

                SyncLogUtil.WriteOperateTranLog(_operateTranAction, _refNo, _refNoOutside, _jsonDataObj, "N", "");
                //Write OperateTran action Log

                //Settlement
                //_rtn=
            } catch (Exception) {

            }

            return _rtn;
        }
    }
}
