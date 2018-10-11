using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.WebApi.OpAPIPage.Model;
using RollsMary.WebAPI.OpAPI.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Web.Http;

namespace RollsMary.WebAPI.OpAPI.Controllers.V1 {
    public class ApiOpAPIController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        private string __dtFormat = "yyyy-MM-dd HH:mm:ss";
        private string __dFormat = "yyyy-MM-dd";

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }
        private byte[] LoadOpsCustPhoto(string pCustName, List<OpApiCustListModel> pCustList, List<OpApiCustBetTranModel> pCustBetTranList, Byte[] pCustPhoto) {
            return RollsMary.WebApi.OpAPIPage.Helper.OpApiPageUtil.GetCustImage(pCustName, pCustList, pCustBetTranList, pCustPhoto);
        }

        [HttpPost]
        public byte[] GetOpsDemoImage() {
            byte[] _photo = null;
            System.Drawing.Image _image = System.Drawing.Image.FromFile(@"C:\\Temp\1.jpg");

            System.Drawing.Image _newImage = Utils.ScaleImage(_image, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE, (int)ConstantString.IMAGERESOLUTION_FOR_DETECTFACE);

            _photo = Utils.ImageToByteArray(_newImage);
            return _photo;
        }

        [HttpPost]
        public byte[] GetOpsCustPhotoDemo() {
            byte[] _photo = null;

            try {
                string _custName = "畢佬";
                List<OpApiCustListModel> _custList = new List<OpApiCustListModel>();
                List<OpApiCustBetTranModel> _cstBetTranList = new List<OpApiCustBetTranModel>();

                _custList.Add(new OpApiCustListModel() { AgentCode_Display = "(AA)001組9999", CustCName = "明哥" });
                _custList.Add(new OpApiCustListModel() { AgentCode_Display = "(AA)001組9999", CustCName = "畢總" });
                _custList.Add(new OpApiCustListModel() { AgentCode_Display = "(AA)001組9999", CustCName = "陳總" });
                _custList.Add(new OpApiCustListModel() { AgentCode_Display = "(AA)001組9999", CustCName = "明哥" });


                _cstBetTranList.Add(new OpApiCustBetTranModel() { Index = 1, RefNo = "YTA100731", Capital = 100, Date = DateTime.Now, WinLoss = 10, Multiply = 22, Rolling = 12, OccupiedRatio = "王100" });
                _cstBetTranList.Add(new OpApiCustBetTranModel() { Index = 2, RefNo = "YTA100833", Capital = 100, Date = DateTime.Now, WinLoss = 10, Multiply = 22, Rolling = 12, OccupiedRatio = "王200" });
                _cstBetTranList.Add(new OpApiCustBetTranModel() { Index = 3, RefNo = "YTA101136", Capital = 100, Date = DateTime.Now, WinLoss = 10, Multiply = 22, Rolling = 12, OccupiedRatio = "王300" });

                var thread = new Thread(() => {
                    _photo = LoadOpsCustPhoto(_custName, _custList, _cstBetTranList, null);
                });
                thread.SetApartmentState(ApartmentState.STA);
                thread.Start();

                while (thread.IsAlive) {
                    System.Threading.Thread.Sleep(20);
                }



            } catch (Exception _ex) {
                // _rtn.ThrowException(_ex);
            }
            return _photo;
        }
        // 1.1 GetOpsCustBlackListInfo
        [HttpPost]
        public OPAPI_GetOpsCustBlackListInfo GetOpsCustBlackListInfo(OPAPI_GetOpsCustBlackListInfoRt _rt) {
            byte[] _rtnPhoto = null;
            OPAPI_GetOpsCustBlackListInfo _rtn = new OPAPI_GetOpsCustBlackListInfo();
            var _rtnCustList = new List<OPAPI_GetOpsCustBlackList>();
            var _rtnPhotoList = new List<OPAPI_GetOpsCustPhoto>();
            var _rtnBetTranList = new List<OPAPI_GetOpsBetTran>();
            List<Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranModel> _custBetRtList = new List<Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranModel>();
            bool _isValid = true;
            try {
                //checking parametersOPAPI_GetOpsCustBlackListInfo
                if (_rt != null) {
                    if (String.IsNullOrEmpty(_rt.AgentCodeIn) && String.IsNullOrEmpty(_rt.AgentCode)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn/AgentCode; ";
                        _isValid = false;
                    }

                    if (String.IsNullOrEmpty(_rt.CustName)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: CustName; ";
                        _isValid = false;
                    }
                }

                if (_isValid) {
                    Data.WS_OPDB.GetCustBlackListRt _custRt = new Data.WS_OPDB.GetCustBlackListRt() { pAgentCodeIn = _rt.AgentCodeIn, pAgentCode = _rt.AgentCode, pCust = _rt.CustName };
                    Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt _betRt = new Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt() { };

                    var _custPhotoList = _webApiInfo.OPAPI_GetCustBlackList(_custRt, ref __errMsg);
                    if (_custPhotoList == null || _custPhotoList.Count() == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "沒有資料";
                        _isValid = false;
                        return _rtn;
                    } else {
                        foreach (var _custPhoto in _custPhotoList) {
                            if (_custPhoto != null && _custPhoto.wCustLst != null && _custPhoto.wCustLst.Count() != 0) {
                                _custPhoto.wCustLst.ToList().ForEach(s => _rtnCustList.Add(new OPAPI_GetOpsCustBlackList() { AgentCodeIn = s.AgentCodeIn, AgentDisplay = s.AgentDisplay, CustCName = s.CustCName, CustomerID = s.CustomerID, IsFromParam = s.IsFromParam, NickName = s.NickName }));
                                _custPhoto.wCustLst.ToList().ForEach(s => _custBetRtList.Add(new Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranModel() { wAgentCodeIn = s.AgentCodeIn, wCustomerRID = s.CustomerID, IsFromParam = s.IsFromParam }));
                            }

                            if (_custPhoto != null && _custPhoto.wPhotoLst != null && _custPhoto.wPhotoLst.Count() != 0) {
                                _custPhoto.wPhotoLst.ToList().ForEach(s => _rtnPhotoList.Add(new OPAPI_GetOpsCustPhoto() { Photo = s.Photo }));
                            }
                        }

                        if (_custBetRtList != null && _custBetRtList.Count() > 0) {
                            string _msg = string.Empty;
                            Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt _betTranRt = new Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt();
                            _betTranRt.pLst = _custBetRtList.ToArray();
                            var _betTranResultLst = _webApiInfo.OPAPI_GetOpsCustBlackList_BetTran(_betTranRt, ref _msg);
                            if (_betTranResultLst != null && _betTranResultLst.Count() > 0) {
                                _betTranResultLst.OrderBy(o => o.wRowId).Take(5).ToList().ForEach(s => _rtnBetTranList.Add(new OPAPI_GetOpsBetTran() { Index = s.wRowId, WinLoss = s.wWinLoss, Capital = s.wCapital, Date = s.wCurDateTime ?? DateTime.Now, Multiply = s.wMutiplyPercentage, OccupiedRatio = s.wOperateCompPortionRemark, RefNo = s.wRefNo, Rolling = s.wRolling }));
                            }
                        }

                        //_webApiInfo.OPAPI_GetOpsCustBlackList_BetTran()
                    }

                    try {
                        string _custName = "";
                        List<OpApiCustListModel> _custList = new List<OpApiCustListModel>();
                        List<OpApiCustBetTranModel> _cstBetTranList = new List<OpApiCustBetTranModel>();

                        if (_rtnCustList != null && _rtnCustList.Count() > 0) {
                            _custList = (from o in _rtnCustList
                                         group o by new { o.AgentDisplay, o.CustCName } into g
                                         select new OpApiCustListModel {
                                             AgentCode_Display = g.Key.AgentDisplay,
                                             CustCName = g.Key.CustCName
                                         }).ToList();
                            _custName = _rtnCustList.Where(r => r.IsFromParam == "Y").Select(s => s.NickName).FirstOrDefault();

                        }
                        if (_rtnBetTranList != null && _rtnBetTranList.Count() > 0) {
                            _rtnBetTranList.ForEach(s => _cstBetTranList.Add(new OpApiCustBetTranModel() { Capital = s.Capital, Date = s.Date, Index = s.Index, Multiply = s.Multiply, OccupiedRatio = s.OccupiedRatio, RefNo = s.RefNo, Rolling = s.Rolling, WinLoss = s.WinLoss }));
                        }

                        var thread = new Thread(() => {
                            _rtnPhoto = LoadOpsCustPhoto(_custName, _custList, _cstBetTranList, _rtnPhotoList.Select(s => s.Photo).FirstOrDefault());
                        });
                        thread.SetApartmentState(ApartmentState.STA);
                        thread.Start();
                        while (thread.IsAlive) {
                            System.Threading.Thread.Sleep(50);
                        }
                        _rtn.CustName = _custName;
                        _rtn.Photo = _rtnPhoto;


                    } catch (Exception _ex) {
                        _rtn.ThrowException(_ex);
                    }
                    _rtn.wSuccess = true;
                    _rtn.wMsg = "";
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }


        [HttpPost]
        public OPAPI_GetInvoiceInfo GetInvoiceInfo(OPAPI_GetInvoiceInfoRt pRt) {
            OPAPI_GetInvoiceInfo _rtn = new OPAPI_GetInvoiceInfo();
            bool _isValid = true;
            string _msg = string.Empty;
            try {
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.RefNo)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: RefNo; ";
                        _isValid = false;
                    }
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_GetInvoiceInfoRt _rt = new Data.WS_OPDB.OPAPI_GetInvoiceInfoRt() { RefNo = pRt.RefNo };
                    Data.WS_OPDB.OPAPI_GetInvoiceInfoResult _dbResult = _webApiInfo.OPAPI_GetInvoiceInfo(_rt, ref _msg);
                    if (_dbResult != null) {
                        _rtn.RefNo = _dbResult.wRefNo;
                        _rtn.CustName = _dbResult.wCustCName;
                        _rtn.CustNo = _dbResult.wCustomerRID;
                    } else {
                        _rtn.RefNo = pRt.RefNo;
                        if (string.IsNullOrEmpty(_msg) || _msg == "OK") {
                            _msg = "Not Record";
                        }
                    }
                    _rtn.wMsg = _msg;
                    if (string.IsNullOrEmpty(_msg) || _msg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                }

            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        [HttpPost]
        public Share.Helper.WsMsg SetCustImage(OPAPI_SetCustImageRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt != null) {
                    if (String.IsNullOrEmpty(pRt.RefNo)) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: RefNo; ";
                        _isValid = false;
                    }

                    if (pRt.ImageBytes == null || pRt.ImageBytes.Count() == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: ImageBytes; ";
                        _isValid = false;
                    }
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetCustImageRt _rt = new Data.WS_OPDB.OPAPI_SetCustImageRt() { RefNo = pRt.RefNo, ImageBytes = pRt.ImageBytes, CustNo = pRt.CustNo };
                    bool _setResult = _webApiInfo.OPAPI_SetCustImage(_rt, ref pMsg);
                    _rtn.wSuccess = _setResult;
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        [HttpPost]
        public string GetList(ListRt pRt) {
            return pRt.AgentCodeIn;
        }

        [HttpPost]
        public Share.Helper.WsMsg OPAPI_SetOperateTableHis(OPAPI_SetOperateTableHisRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.operate_table_his_lst == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: operate_table_his_lst; ";
                    _isValid = false;
                }

                string _pXMLStr = "";
                if (pRt.operate_table_his_lst != null) {
                    List<OperateTableHisXmlModel> _xmlList = new List<OperateTableHisXmlModel>();
                    foreach (var item in pRt.operate_table_his_lst) {
                        _xmlList.Add(new OperateTableHisXmlModel() {
                            RowID = item.row_id,
                            wOperateTranRID = item.operate_tran_rid,
                            wCurDateTime = item.cur_datetime,
                            wTableName = item.table_name,
                            wTableLimit = item.table_limit,
                            wTableAmt = item.table_amt,
                            wWinLoss = item.winloss,
                            wRolling = item.rolling,
                            wStatus = item.status,
                            wUpdBy = item.update_by,
                            wUpdDt = item.update_datetime,
                            RecordState = item.record_state

                        });
                    }
                    _pXMLStr = AcsFabric.Data.Helper.Transform.ToXML<OperateTableHisXmlModel>(_xmlList).InnerXml;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOperateTableHisRt _rt = new Data.WS_OPDB.OPAPI_SetOperateTableHisRt() {
                        pXMLStr = _pXMLStr,
                        bMainCompNo = pRt.bMainCompNo,
                        bNonceToken = pRt.bNonceToken,
                    };
                    _webApiInfo.OPAPI_SetOperateTableHis(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        [HttpPost]
        public OperateTableHisList OPAPI_GetOperateTableHisList(OPAPI_GetOperateTableHisListRt pRt) {
            OperateTableHisList _rtn = new OperateTableHisList();
            List<OperateTableHis> _othList = new List<OperateTableHis>();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.operate_tran_rid == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: operate_tran_rid; ";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_GetOperateTableHisListRt _rt = new Data.WS_OPDB.OPAPI_GetOperateTableHisListRt() {
                        pOperateTranRID = pRt.operate_tran_rid
                    };
                    var retList = _webApiInfo.OPAPI_GetOperateTableHisList(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        foreach (var item in retList) {
                            _othList.Add(new OperateTableHis() {
                                row_id = item.RowID,
                                operate_tran_rid = item.wOperateTranRID,
                                cur_datetime = item.wCurDateTime,
                                table_name = item.wTableName,
                                table_limit = item.wTableLimit,
                                table_amt = item.wTableAmt,
                                winloss = item.wWinLoss,
                                rolling = item.wRolling,
                                update_by = item.wUpdBy,
                                update_datetime = item.wUpdDt,
                                status = item.wStatus,
                                update_by_cname = item.wUpdByCName
                            });
                        }

                        _rtn.data = _othList;
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        //OP#20766 營運派單API
        #region OP#20766 營運派單API

        //OP#20766 營運派單API  1.查看Staff上班通知/某條Staff上班通知 SP: [apiGet].[OPAPI_GetOpFollowStaffInfo]
        [HttpPost]
        public OPAPI_GetOpFollowStaffInfoList GetOpFollowStaffInfo(OPAPI_GetOpFollowStaffInfoListRt pRt) {
            OPAPI_GetOpFollowStaffInfoList _rtn = new OPAPI_GetOpFollowStaffInfoList();
            List<OPAPI_GetOpFollowStaffInfo> _fsList = new List<OPAPI_GetOpFollowStaffInfo>();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.follow_by == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Missing parameter: follow_by; ";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_GetOpFollowStaffInfoRt _rt = new Data.WS_OPDB.OPAPI_GetOpFollowStaffInfoRt() {
                        pFollowBy = pRt.follow_by,
                        //pDate = pRt.date,
                        //pShift = pRt.shift

                    };
                    var retList = _webApiInfo.OPAPI_GetOpFollowStaffInfo(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        foreach (var item in retList) {
                            _fsList.Add(new OPAPI_GetOpFollowStaffInfo() {
                                row_id = item.RowID,
                                follow_by = item.wFollowBy,
                                date = item.wDate,
                                shift = item.wShift,
                                shift_name = item.wShiftName,
                                shift_short_name = item.wShiftShortName,
                                start_date_time = item.wStartDateTime,
                                end_date_time = item.wEndDateTime,
                                status = item.wStatus,
                                duty_location = item.wDutyLocation,
                                duty_site_code = item.wDutySiteCode,
                                duty_location_name = item.wDutyLocationName,
                                duty_site_name = item.wDutySiteCodeName,
                                last_reject_reason = item.wLastRejectReason,

                                follow_by_name = item.wFollowByCName,
                                last_reject_type = item.wLastRejectType,
                                off_duty_date_time = item.wOffDutyDateTime,
                                on_duty_date_time = item.wOnDutyDateTime,
                                on_duty_flag = item.wOnDutyFlag,
                                status_name = item.wStatusName,
                                to_location = item.wToLocation,
                                to_location_name = item.wToLocationName,
                                to_site_code = item.wToSiteCode,
                                to_site_name = item.wToSiteCodeName,
                                work_notification = item.wWorkNotification

                            });
                        }
                        _rtn.data = _fsList;
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        // OP#20766 營運派單API 2.確認上班或/拒絕上班 / 下班 SP:[apiSet].[OPAPI_SetOpFollowStaffStatus]
        [HttpPost]
        public Share.Helper.WsMsg SetOpFollowStaffStatus(OPAPI_SetOpFollowStaffStatusRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.follow_by == null || pRt.status == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: follow_by/status/";
                    _isValid = false;
                }
                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOpFollowStaffStatusRt _rt = new Data.WS_OPDB.OPAPI_SetOpFollowStaffStatusRt() {
                        pFollowBy = pRt.follow_by,
                        //pDate = pRt.date,
                        //pShift = Convert.ToInt32(pRt.shift),
                        pStatus = pRt.status,
                        pRejectReason = pRt.reject_reason,
                        pRemark = pRt.remark
                    };
                    _webApiInfo.OPAPI_SetOpFollowStaffStatus(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        //OP#20766 營運派單API 3.查看Staff位置轉移信息
        [HttpPost]
        public OPAPI_GetOpStaffLocationMovementInfoList GetOpStaffLocationMovementInfo(OPAPI_GetOpStaffLocationMovementInfoRt pRt) {

            OPAPI_GetOpStaffLocationMovementInfoList _rtn = new OPAPI_GetOpStaffLocationMovementInfoList();
            List<OPAPI_GetOpStaffLocationMovementInfo> _fsList = new List<OPAPI_GetOpStaffLocationMovementInfo>();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.follow_by == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Missing parameter: follow_by; ";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoRt _rt = new Data.WS_OPDB.OPAPI_GetOpStaffLocationMovementInfoRt() {
                        pFollowBy = pRt.follow_by,
                        //pDate = pRt.date,
                        //pShift = pRt.shift

                    };
                    var retList = _webApiInfo.OPAPI_GetOpStaffLocationMovementInfo(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        foreach (var item in retList) {
                            _fsList.Add(new OPAPI_GetOpStaffLocationMovementInfo() {
                                staff_location_movement_rid = item.wOpStaffLocationMovementRid,
                                follow_staff_rid = item.wOpFollowStaffRID,
                                cur_date_time = item.wCurDateTime,
                                follow_by = item.wFollowBy,
                                duty_location = item.wDutyLocation,
                                duty_site_code = item.wDutySiteCode,
                                duty_location_org = item.wDutyLocation,
                                duty_sitecode_org = item.wDutySiteCode_Org,
                                duty_location_name = item.wDutyLocationName,
                                duty_site_name = item.wDutySiteCodeName,
                                duty_location_org_name = item.wDutyLocation_OrgName,
                                duty_site_org_name = item.wDutySiteCode_OrgName,
                            });
                        }

                        _rtn.data = _fsList;
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        //OP#20766 營運派單API  4.位置轉移拒絕或接受  SP: [apiSet].[OPAPI_SetOpStaffLocationMovementStatus]
        [HttpPost]
        public Share.Helper.WsMsg SetOpStaffLocationMovementStatus(OPAPI_SetOpStaffLocationMovementStatusRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.staff_location_movement_rid == null || string.IsNullOrWhiteSpace(pRt.status)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: staff_location_movement_rid/status";
                    _isValid = false;
                } else if (pRt.status == "R" && string.IsNullOrWhiteSpace(pRt.reject_reason)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: reject_reason";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOpStaffLocationMovementStatusRt _rt = new Data.WS_OPDB.OPAPI_SetOpStaffLocationMovementStatusRt() {
                        pOpStaffLocationMovementRid = pRt.staff_location_movement_rid,
                        pRejectReason = pRt.reject_reason,
                        pStatus = pRt.status,
                    };
                    _webApiInfo.OPAPI_SetOpStaffLocationMovementStatus(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        //OP#20766 營運派單API  5.查看Staff未接單/已接單(包括普通派單和轉移)
        [HttpPost]
        public OPAPI_GetOperateTranFollowList GetOperateTranFollowList(OPAPI_GetOperateTranFollowListRt pRt) {
            OPAPI_GetOperateTranFollowList _rtn = new OPAPI_GetOperateTranFollowList();
            List<OPAPI_GetOperateTranFollow> _fsList = new List<OPAPI_GetOperateTranFollow>();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.follow_by == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg = "Missing parameter: follow_by; ";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_GetOperateTranFollowListRt _rt = new Data.WS_OPDB.OPAPI_GetOperateTranFollowListRt() {
                        pFollowBy = pRt.follow_by,
                        //pDate = pRt.date,
                        //pShift = pRt.shift
                        pType = pRt.type
                    };
                    var retList = _webApiInfo.OPAPI_GetOperateTranFollowList(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        foreach (var item in retList) {
                            _fsList.Add(new OPAPI_GetOperateTranFollow() {
                                agent_cname = item.wAgentCName,
                                agent_code_display = item.wAgentCode_Display,
                                agent_code_in = item.wAgentCodeIn,
                                cust_nick_name = item.wCustNickName,
                                duty_location = item.wDutyLocation,
                                duty_location_name = item.wDutyLocationName,
                                duty_site_code = item.wDutySiteCode,
                                duty_site_name = item.wDutySiteCodeName,
                                follow_type = item.wFollowType,
                                follow_group_id = item.wFollowGroupID,
                                follow_staff_rid = item.wOpFollowStaffRID,
                                is_operate_closed = item.wIsOperateClosed,
                                operate_tran_follow_rid = item.wOperateTranFollowRid,
                                ref_no = item.wRefNo,
                                rolling = item.wRolling,
                                status = item.wStatus,
                                type = item.wType,
                                win_loss = item.wWinLoss,
                            });
                        }

                        _rtn.data = _fsList;
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }


        //OP#20766 營運派單API    6.接單確認/拒絕：  準備兩個API合并為一個
        /*API:SetOperateTranFollowDtlStatus（普通派單）
         SetOperateTranFollowMovementStatus（轉移）
        */
        [HttpPost]
        public Share.Helper.WsMsg SetOperateTranFollowMovementStatus(OPAPI_SetOperateTranFollowMovementStatusRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.operate_tran_follow_movement_rid == null || pRt.follow_staff_rid == null || string.IsNullOrWhiteSpace(pRt.status)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: operate_tran_follow_movement_rid/follow_staff_rid/status ";
                    _isValid = false;
                } else if (pRt.status == "R" && string.IsNullOrWhiteSpace(pRt.reject_reason)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: reject_reason";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOperateTranFollowMovementStatusRt _rt = new Data.WS_OPDB.OPAPI_SetOperateTranFollowMovementStatusRt() {
                        pOperateTranFollowMovementRid = pRt.operate_tran_follow_movement_rid,
                        pOpFollowStaffRID = pRt.follow_staff_rid,
                        pRejectReason = pRt.reject_reason,
                        pRemark = pRt.remark,
                        pStatus = pRt.status,
                    };
                    _webApiInfo.OPAPI_SetOperateTranFollowMovementStatus(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        [HttpPost]
        public Share.Helper.WsMsg SetOperateTranFollowDtlStatus(OPAPI_SetOperateTranFollowDtlStatusRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || pRt.operate_tran_follow_dtl_rid == null || pRt.follow_staff_rid == null || string.IsNullOrWhiteSpace(pRt.status)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: operate_tran_follow_dtl_rid/follow_staff_rid/status ";
                    _isValid = false;
                } else if (pRt.status == "R" && string.IsNullOrWhiteSpace(pRt.reject_reason)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: reject_reason";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOperateTranFollowDtlStatusRt _rt = new Data.WS_OPDB.OPAPI_SetOperateTranFollowDtlStatusRt() {
                        pOperateTranFollowDtlRid = pRt.operate_tran_follow_dtl_rid,
                        pOpFollowStaffRID = pRt.follow_staff_rid,
                        pRejectReason = pRt.reject_reason,
                        pRemark = pRt.remark,
                        pStatus = pRt.status,
                    };
                    _webApiInfo.OPAPI_SetOperateTranFollowDtlStatus(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }

        [HttpPost]
        public Share.Helper.WsMsg SetOperateTranFollowStatus(OPAPI_SetOperateTranFollowStatusRt pRt) {
            Share.Helper.WsMsg _rtn = new Share.Helper.WsMsg();
            bool _isValid = true;
            string pMsg = string.Empty;
            try {
                if (pRt == null || string.IsNullOrWhiteSpace(pRt.follow_type) || pRt.follow_group_id == null || pRt.follow_staff_rid == null || string.IsNullOrWhiteSpace(pRt.status)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: follow_type/follow_group_id/follow_staff_rid/status ";
                    _isValid = false;
                } else if (pRt.status == "R" && string.IsNullOrWhiteSpace(pRt.reject_reason)) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter: reject_reason";
                    _isValid = false;
                }

                if (_isValid) {
                    Data.WS_OPDB.OPAPI_SetOperateTranFollowStatusRt _rt = new Data.WS_OPDB.OPAPI_SetOperateTranFollowStatusRt() {
                        pFollowType = pRt.follow_type,
                        pFollowGroupID = pRt.follow_group_id,
                        pOpFollowStaffRID = pRt.follow_staff_rid,
                        pRejectReason = pRt.reject_reason,
                        pRemark = pRt.remark,
                        pStatus = pRt.status,
                    };
                    _webApiInfo.OPAPI_SetOperateTranFollowStatus(_rt, ref pMsg);
                    if (string.IsNullOrEmpty(pMsg) || pMsg == "OK") {
                        _rtn.wSuccess = true;
                    } else {
                        _rtn.wSuccess = false;
                    }
                    _rtn.wMsg = pMsg;
                }
            } catch (Exception _ex) {
                _rtn.wMsg = _ex.Message;
            }
            return _rtn;
        }
        #endregion OP#20766 營運派單API
    }
}