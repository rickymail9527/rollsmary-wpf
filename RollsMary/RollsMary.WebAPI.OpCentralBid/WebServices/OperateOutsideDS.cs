using PushSharp;
using PushSharp.Android;
using RollsMary.Data;
using RollsMary.Data.DataContext.OpCentralDbContext;
using RollsMary.Data.Infos.OpCentralDb;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.OpCentralBid.Helpers;
using RollsMary.WebAPI.OpCentralBid.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.OpCentralBid.WebServices {
    public class OperateOutsideDS {
        private string __Default_LocationGrp = "mac01";
        private int __Default_CompNo = 10;
        private Int64 __Default_UpdBy = 1000000000;
        private DateTime __now = DateTime.UtcNow.AddHours(8);

        public Op_WsOpMsg NewOrEditGame(string pRefNoOutside, int pSeqNo, string pAgentCode, string pAgentName, string pGameSiteName, decimal pGameSiteTax, string pTableName,
            string pPlayType, string pCommType, decimal pCommRate, decimal pCompCommRate, string pIsAllowSubmitRatio,
            decimal pCapitalAmt, string pCapitalCurrCode, decimal pCapitalFxRate, decimal pCapitalFxRateDiv, decimal pCapitalToCompFxRate, decimal pCapitalToCompFxRateDiv,
            decimal pCustAmt, string pCustCurrCode, decimal pCustFxRate, decimal pCustFxRateDiv, decimal pCustToCompFxRate, decimal pCustToCompFxRateDiv,
            decimal pMultiplyOutside, decimal pMultiply, string pRemark, string pOpCompGroup, string pFromCompGroup, List<WsOperateTranCompModel> pCompLst,
            List<WsOperateTranCustHisModel> pCustHisLst,
            string pGunterID, string pGunterLogin, string pGunterPassword) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();

            DateTime _now = DateTime.UtcNow.AddHours(8);
            string _cageCodeIn = __Default_CompNo.ToString() + "00000001";
            decimal _amountHKD = 0;
            string _introducer = string.Empty;
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            var _qIntroducer = _opCentralInfo.GetSysTableByItemCode(new Data.RequestModels.OpCentralDb.GetSysTableByItemCodeRt() { pItemCode = "OPERATE_OUTSIDE_INTRODUCER" }, ref _msg);
            if (_msg != "OK") {
                _rtn.wMsg = _msg;
                return _rtn;
            } else {
                if (_qIntroducer != null && _qIntroducer.Any()) {
                    _introducer = _qIntroducer.FirstOrDefault().wValue;
                }
                GetOperateTranDtlByRefNoOutsideBySeqNoResult _data = new GetOperateTranDtlByRefNoOutsideBySeqNoResult() {
                    wOperateTranRID = 0,
                    wSeqNo = pSeqNo,
                    wCompNo = __Default_CompNo,
                    wCageCodeIn = _cageCodeIn,
                    wCurDateTime = _now,
                    wDate = DateTime.UtcNow.AddHours(8),
                    wShift = "1",
                    wPeriodCodeIn = __Default_CompNo + "_" + DateTime.UtcNow.AddHours(8).ToString("yyyyMM") + "_00",
                    wGameSite = "",
                    wAgentCodeIn = _introducer,
                    wIntroducer = _introducer,
                    wRollTranNo = "",
                    wRemark = "",
                    wStatusPlace = "2",
                    wStatusOperate = "1",
                    wStatusSMS = "0",
                    wCapitalTemp = 0,
                    wCapitalTempSMS = 0,
                    wRolling = 0,
                    wWinLoss = 0,
                    wAgentCode_Display = "",
                    wAgentCName = "",
                    wIntroducerAgentCode_Display = "",
                    wIntroducerAgentCName = "",
                    wCustomerRID = null,
                    wRefNo = "",
                    wHRowID = 0,
                    wSendAgentSMS = "N",
                    wIsMainIntroduce = "",
                    wIsAllowSubmitRatio = "N",
                    wCompGroup = pOpCompGroup
                };

                var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
                    pRefNoOutside = pRefNoOutside,
                    pSeqNo = pSeqNo,
                    pIsCentralRequest = false
                }, ref _msg);
                if (_msg != "OK") {
                    _rtn.wMsg = _msg;
                    return _rtn;
                } else {
                    string _isUpdateOperateTranComp = "Y";
                    if (_qData != null && _qData.Any()) {
                        _data = _qData.FirstOrDefault();
                    }

                    //續場要取回首場的wOperateTranRID, 續場一定係 開單公司call的, 所以false
                    if (pSeqNo > 1) {
                        var _firstSeqTran = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt {
                            pRefNoOutside = pRefNoOutside,
                            pSeqNo = 1,
                            pIsCentralRequest = false
                        }, ref _msg);
                        if(_msg != "OK") {
                            _rtn.wMsg = _msg;
                            return _rtn;
                        } else {
                            if (_firstSeqTran != null && _firstSeqTran.Count() > 0) {
                                _data.wOperateTranRID = _firstSeqTran.Select(s => s.wOperateTranRID).FirstOrDefault();
                            }
                        }
                    }

                    _data.wGameSiteTax = pGameSiteTax;
                    _data.wMutiplyPercentage = pMultiply;
                    _data.wCommType = pCommType;
                    _data.wCommRate = pCommRate;
                    _data.wTableName = pTableName;
                    _data.wPlayType = pPlayType;
                    _data.wCustCName = pAgentName;
                    _data.wCapital = pCapitalAmt;
                    _data.wCapitalCurrCode = pCapitalCurrCode;
                    _data.wCapitalFxRate = pCapitalFxRate;
                    _data.wCustAmount = pCustAmt;
                    _data.wCustCurrCode = pCustCurrCode;
                    _data.wCustFxRate = pCustFxRate;
                    _data.wAmount = _amountHKD;
                    _data.wGameSiteName = pGameSiteName;
                    _data.wExternalAgentCodeName = pAgentCode + " " + pAgentName;
                    _data.wCapitalFxRateDiv = pCapitalFxRateDiv;
                    _data.wCustFxRateDiv = pCustFxRateDiv;
                    _data.wCustToCompFxRate = pCustToCompFxRate;
                    _data.wCustToCompFxRateDiv = pCustToCompFxRateDiv;
                    _data.wCapitalToCompFxRate = pCapitalToCompFxRate;
                    _data.wCapitalToCompFxRateDiv = pCapitalToCompFxRateDiv;
                    _data.wCompCommRate = pCompCommRate;
                    _data.wOnTableCapitalAmt = _amountHKD;
                    _data.wRefNoOutside = pRefNoOutside;
                    _data.wMultiplyOutside = pMultiplyOutside;
                    _data.wIsAllowSubmitRatio = pIsAllowSubmitRatio;
                    _data.wGunterID = pGunterID;
                    _data.wGunterLogin = pGunterLogin;
                    _data.wGunterPassword = pGunterPassword;

                    // 已佔成中的營運公司, 只係for central用的
                    List<GetOperateTranCompListResult> _dataCompToSave = new List<GetOperateTranCompListResult>();
                    int _i = 0;
                    if (pCompLst != null) {
                        foreach(WsOperateTranCompModel _pComp in pCompLst) {
                            _dataCompToSave.Add(new GetOperateTranCompListResult() {
                                RowID = _i,
                                wOperateCompRID = _data.wOperateTranRID,
                                wOperateTranRID = _pComp.wOperateTranRID,
                                wRatio = _pComp.wRatio,
                                wUpdBy = 0,
                                wUpdDt = DateTime.UtcNow.AddHours(8),
                                wFromApp = _pComp.wFromApp,
                                wAgentCodeInBid = "0",
                                wCommRate = pCommRate,
                                wCName = "",
                                wIsOutside = "N"
                            });

                            _i++;
                        }
                    }

                    //
                    List<GetOperateTranCustHisResult> _custHisLst = new List<GetOperateTranCustHisResult>();
                    if (pCustHisLst != null) {
                        foreach(WsOperateTranCustHisModel _pCustHis in pCustHisLst) {
                            _custHisLst.Add(new GetOperateTranCustHisResult() {
                                RowID = _pCustHis.RowID,
                                wOperateTranRID = _pCustHis.wOperateTranRID,
                                wOperateTranDate = _pCustHis.wOperateTranDate,
                                wCapitalHKD = _pCustHis.wCapitalHKD,
                                wRollingHKD = _pCustHis.wRollingHKD,
                                wWinLossHKD = _pCustHis.wWinLossHKD,
                                wUpdDt = _pCustHis.wUpdDt,
                                wAddCapital = _pCustHis.wAddCapital
                            });
                        }
                    }

                    try {
                        Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt _rt = new Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt();
                        _rt.pMainCompNo = __Default_CompNo;
                        _rt.pUsrLineGrp = "";
                        _rt.pIsOutside = _isUpdateOperateTranComp == "Y" ? "N" : "Y";
                        _rt.pOperateTranDtl = _data;
                        _rt.pOperateTranCompLst = _dataCompToSave;
                        _rt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                        _rt.pOperateTranCustHisLst = _custHisLst;
                        long _RowID = _opCentralInfo.OperateTranInsertUpdate(_rt, ref _msg);
                        _rtn.wSuccess = true;
                        _rtn.wRID = _RowID;
                    }
                    catch(Exception ex) {
                        ErrLogUtil.WriteEvtLog(ex);
                        _rtn.wMsg = ex.Message + ex.InnerException.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                    }

                }

            }
            return _rtn;
        }

        public Op_WsOpMsg StartGame(string pRefNoOutside,int pSeqNo) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
                pRefNoOutside = pRefNoOutside,
                pSeqNo = pSeqNo,
                pIsCentralRequest = false
            },ref _msg);

            if (_msg != "OK") {
                _rtn.wMsg = _msg;
                return _rtn;
            } else {
                foreach(GetOperateTranDtlByRefNoOutsideBySeqNoResult _data in _qData) {
                    _data.wStatusOperate = "2";
                    _data.wStatusPlace = "2";
                    _data.wOpenBalance = _data.wCapital;
                    _data.wIsAllowSubmitRatio = "N";
                    _data.wUpdBy = __Default_UpdBy;
                    _data.wUpdDt = __now;
                    try {
                        Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt _rt = new Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt();
                        _rt.pMainCompNo = __Default_CompNo;
                        _rt.pUsrLineGrp = "";
                        _rt.pIsOutside = "Y";
                        _rt.pOperateTranDtl = _data;
                        _rt.pOperateTranCompLst = new List<GetOperateTranCompListResult>();
                        _rt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                        _rt.pOperateTranCustHisLst = new List<GetOperateTranCustHisResult>();
                        long _RowID = _opCentralInfo.OperateTranInsertUpdate(_rt, ref _msg);
                        _rtn.wSuccess = true;
                        _rtn.wRID = _RowID;
                    } catch (Exception ex){
                        ErrLogUtil.WriteEvtLog(ex);
                        _rtn.wMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                    }
                }
            }
            return _rtn;
        }

        public Op_WsOpMsg AddCapital(string pRefNoOutside, int pSeqNo, decimal pAddCapitalAmt) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
                pRefNoOutside = pRefNoOutside,
                pSeqNo = pSeqNo,
                pIsCentralRequest = false
            }, ref _msg);

            if (_msg != "OK") {
                _rtn.wMsg = _msg;
                return _rtn;
            } else {
                foreach (GetOperateTranDtlByRefNoOutsideBySeqNoResult _data in _qData) {
                    _data.wStatusOperate = "5";
                    _data.wStatusPlace = "2";
                    _data.wCapitalTemp = pAddCapitalAmt;
                    _data.wUpdBy = __Default_UpdBy;
                    _data.wUpdDt = __now;

                    try {
                        Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt _rt = new Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt();
                        _rt.pMainCompNo = __Default_CompNo;
                        _rt.pUsrLineGrp = "";
                        _rt.pIsOutside = "Y";
                        _rt.pOperateTranDtl = _data;
                        _rt.pOperateTranCompLst = new List<GetOperateTranCompListResult>();
                        _rt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                        _rt.pOperateTranCustHisLst = new List<GetOperateTranCustHisResult>();
                        long _RowID = _opCentralInfo.OperateTranInsertUpdate(_rt, ref _msg);
                        _rtn.wSuccess = true;
                        _rtn.wRID = _RowID;
                    } catch (Exception ex) {
                        ErrLogUtil.WriteEvtLog(ex);
                        _rtn.wMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                    }
                }
            }

            return _rtn;
        }

        public Op_WsOpMsg Settlement(ApiWsOpSettlementModel pApi) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg() { wSuccess = false };
            //try {
            //    string _msg = string.Empty;
            //    string _message = string.Empty;
            //    string _json = string.Empty;
            //    int? pRtnCode = -1;
            //    OpCentralInfo _opCentralInfo = new OpCentralInfo();
            //    var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
            //        pRefNoOutside = pApi.pRefNoOutside,
            //        pSeqNo = pApi.pSeqNo,
            //        pIsCentralRequest = false
            //    }, ref _msg);
            //    if (_msg != "OK") {
            //        _rtn.wMsg = _msg;
            //        return _rtn;
            //    } else {
            //        if (_qData.Any()) {
            //            foreach(GetOperateTranDtlByRefNoOutsideBySeqNoResult _spdata in _qData) {

            //            }
            //        }
            //    }
            //}
            return _rtn;
        }

        public Op_WsOpMsg CancelGame(string pRefNoOutside,int pSeqNo) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
                pRefNoOutside = pRefNoOutside,
                pSeqNo = pSeqNo,
                pIsCentralRequest = false
            }, ref _msg);

            if (_msg != "OK") {
                _rtn.wMsg = _msg;
                return _rtn;
            } else {
                foreach (GetOperateTranDtlByRefNoOutsideBySeqNoResult _data in _qData) {
                    _data.wStatusOperate = "4";
                    _data.wStatusPlace = "2";
                    _data.wUpdBy = __Default_UpdBy;
                    _data.wUpdDt = __now;

                    try {
                        Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt _rt = new Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt();
                        _rt.pMainCompNo = __Default_CompNo;
                        _rt.pUsrLineGrp = "";
                        _rt.pIsOutside = "Y";
                        _rt.pOperateTranDtl = _data;
                        _rt.pOperateTranCompLst = new List<GetOperateTranCompListResult>();
                        _rt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                        _rt.pOperateTranCustHisLst = new List<GetOperateTranCustHisResult>();
                        long _RowID = _opCentralInfo.OperateTranInsertUpdate(_rt, ref _msg);
                        _rtn.wSuccess = true;
                        _rtn.wRID = _RowID;
                    } catch (Exception ex) {
                        ErrLogUtil.WriteEvtLog(ex);
                        _rtn.wMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                    }
                }
            }

            return _rtn;
        }

        public Op_WsOpMsg CloseGame(string pRefNoOutside, int pSeqNo, decimal pRolling, decimal pWinLoss) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            var _qData = _opCentralInfo.GetOperateTranDtlByRefNoOutsideBySeqNo(new Data.RequestModels.OpCentralDb.GetOperateTranDtlByRefNoOutsideBySeqNoRt() {
                pRefNoOutside = pRefNoOutside,
                pSeqNo = pSeqNo,
                pIsCentralRequest = false
            }, ref _msg);

            if (_msg != "OK") {
                _rtn.wMsg = _msg;
                return _rtn;
            } else {
                foreach (GetOperateTranDtlByRefNoOutsideBySeqNoResult _data in _qData) {
                    _data.wStatusOperate = "6";
                    _data.wStatusPlace = "2";
                    _data.wRolling = pRolling;
                    _data.wWinLoss = pWinLoss;
                    _data.wUpdBy = __Default_UpdBy;
                    _data.wUpdDt = __now;

                    try {
                        Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt _rt = new Data.RequestModels.OpCentralDb.OperateTranInsertUpdateRt();
                        _rt.pMainCompNo = __Default_CompNo;
                        _rt.pUsrLineGrp = "";
                        _rt.pIsOutside = "Y";
                        _rt.pOperateTranDtl = _data;
                        _rt.pOperateTranCompLst = new List<GetOperateTranCompListResult>();
                        _rt.pOperateTranIOULst = new List<GetOperateTranIOUListResult>();
                        _rt.pOperateTranCustHisLst = new List<GetOperateTranCustHisResult>();
                        long _RowID = _opCentralInfo.OperateTranInsertUpdate(_rt, ref _msg);
                        _rtn.wSuccess = true;
                        _rtn.wRID = _RowID;
                    } catch (Exception ex) {
                        ErrLogUtil.WriteEvtLog(ex);
                        _rtn.wMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
                    }
                }
            }

            return _rtn;
        }

        public Op_WsOpMsg ChangeAllowTranForBid(string pRefNoOutside, bool pIsAllow) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            try {
                OpCentralInfo _opCentralInfo = new OpCentralInfo();
                string _msg = string.Empty;
                _opCentralInfo.OperateUpdateAllowTranForBid(new Data.RequestModels.OpCentralDb.OperateUpdateAllowTranForBidRt() {
                    pRefNoOutside=pRefNoOutside,
                    pIsAllow=pIsAllow==true?'Y':'N'
                }, ref _msg);
                if (_msg == "OK") {
                    _rtn.wMsg = _msg;
                    return _rtn;
                } else {
                    _rtn.wSuccess = true;
                }

            } catch(Exception ex) {
                ErrLogUtil.WriteEvtLog(ex);
                _rtn.wMsg = ex.Message + Environment.NewLine + "-------" + Environment.NewLine + ex.StackTrace;
            }
            return _rtn;
        }

        public Op_WsOpMsg PushNewTranForBid(string pGunterLogin,string pGunterPassword,string pGameSiteName, decimal pMultiplyPercentage, decimal pOccupiedPercentage) {
            Op_WsOpMsg _rtn = new Op_WsOpMsg();
            OpCentralInfo _opCentralInfo = new OpCentralInfo();
            string _msg = string.Empty;
            string[] regLst = _opCentralInfo.GetAppsRegistrationInfoByAppsID(new Data.RequestModels.OpCentralDb.GetAppsRegistrationInfoByAppsIDRt() { pAppsID = "RollexOperate" },ref _msg).Select(s => s.wRegistrationID).ToArray();
            string _gunterInfo = "";
            if (_msg == "OK" && regLst != null && regLst.Any()) {
                _gunterInfo = ",\"wGunterLogin\":\"" + pGunterLogin + "\""
                              + ",\"wGunterPassword\":\"" + pGunterPassword + "\"";

                System.Threading.Tasks.TaskFactory _taskFactory = new System.Threading.Tasks.TaskFactory();
                foreach(string _regID in regLst) {
                    string _message = Lang.global_btnAddNew + pGameSiteName + ", " + (pMultiplyPercentage - pOccupiedPercentage).ToString("#,##0.####") + "%";
                    string _json = "{\"wMessage\":\"" + _message + "\""
                                    + ",\"wType\":\"NEW_TRAN_FOR_BID\""
                                    + ",\"wSmsDtlRID\":\"" + "" + "\""
                                    + _gunterInfo
                                    + "}";
                    _taskFactory.StartNew(()=>OperateAppPushNotification(_regID,_json));
                }
            }

            _rtn.wSuccess = true;

            return _rtn;
        }

        private void push_OnChannelDestroyed(object sender) {
            bool BreakHere = true;
        }

        private void push_OnChannelCreated(object sender, PushSharp.Core.IPushChannel pushChannel) {
            bool BreakHere = true;
        }

        private void push_OnDeviceSubscriptionChanged(object sender, string oldSubscriptionId, string newSubscriptionId, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        private void push_OnDeviceSubscriptionExpired(object sender, string expiredSubscriptionId, DateTime expirationDateUtc, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        private void push_OnNotificationFailed(object sender, PushSharp.Core.INotification notification, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnServiceException(object sender, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnChannelException(object sender, PushSharp.Core.IPushChannel pushChannel, Exception error) {
            bool BreakHere = true;
        }

        private void push_OnNotificationSent(object sender, PushSharp.Core.INotification notification) {
            bool BreakHere = true;
        }

        public void OperateAppPushNotification(string pRegistrationID, string pJson, bool pSendNow = true) {
            var push = new PushBroker();

            //Wire up the events for all the services that the broker registers
            push.OnNotificationSent += push_OnNotificationSent;
            push.OnChannelException += push_OnChannelException;
            push.OnServiceException += push_OnServiceException;
            push.OnNotificationFailed += push_OnNotificationFailed;
            push.OnDeviceSubscriptionExpired += push_OnDeviceSubscriptionExpired;
            push.OnDeviceSubscriptionChanged += push_OnDeviceSubscriptionChanged;
            push.OnChannelCreated += push_OnChannelCreated;
            push.OnChannelDestroyed += push_OnChannelDestroyed;

            //---------------------------
            // ANDROID GCM NOTIFICATIONS
            //---------------------------
            //Configure and start Android GCM
            //IMPORTANT: The API KEY comes from your Google APIs Console App, under the API Access section, 
            //  by choosing 'Create new Server key...'
            //  You must ensure the 'Google Cloud Messaging for Android' service is enabled in your APIs Console
            if (pSendNow) {
                string _senderID = "944213124327";
                string _senderAuthToken = "AIzaSyACdMJOxVUItiWt8uTLTXAaBzk9y8ltzuw";
                string _applicationIDPackageName = "com.acs.RollexOperate";

                push.RegisterGcmService(new GcmPushChannelSettings(_senderID, _senderAuthToken, _applicationIDPackageName));
                //Fluent construction of an Android GCM Notification
                //IMPORTANT: For Android you MUST use your own RegistrationId here that gets generated within your Android app itself!

                push.QueueNotification(new GcmNotification().ForDeviceRegistrationId(pRegistrationID)//pRegistrationID)
                                  .WithJson(pJson));

                //Stop and wait for the queues to drains
                push.StopAllServices();
            } else {
                //舊版是在RollsMary裡面的寫的Log,這裡是用新的數據庫RollsMary_Operate_Central,所以先hold住
                //WriteApiLog(0, "OP_PUSH_NOTIFICATION", pRegistrationID, pJson, "O", "Rollex", "", 0);
            }
        }

    }
}