using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.WebAPI.OpAPI.Models;
using System;
using System.Collections.Generic;
using System.Linq;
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


        // 1.1 GetOpsCustBlackListInfo
        [HttpPost]
        public OPAPI_GetOpsCustBlackListInfo GetOpsCustBlackListInfo(OPAPI_GetOpsCustBlackListInfoRt _rt) {
            OPAPI_GetOpsCustBlackListInfo _rtn = new OPAPI_GetOpsCustBlackListInfo();
            _rtn.CustList = new List<OPAPI_GetOpsCustBlackList>();
            _rtn.PhotoList = new List<OPAPI_GetOpsCustPhoto>();
            _rtn.BetTranList = new List<OPAPI_GetOpsBetTran>();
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
                        _rtn.wMsg += "沒有找到黑名單的相似客人";
                        _isValid = false;
                        return _rtn;
                    } else {
                        foreach (var _custPhoto in _custPhotoList) {
                            if (_custPhoto != null && _custPhoto.wCustLst != null && _custPhoto.wCustLst.Count() != 0) {
                                _custPhoto.wCustLst.ToList().ForEach(s => _rtn.CustList.Add(new OPAPI_GetOpsCustBlackList() { AgentCodeIn = s.AgentCodeIn, AgentDisplay = s.AgentDisplay, CustCName = s.CustCName, CustomerID = s.CustomerID, IsFromParam = s.IsFromParam }));
                                _custPhoto.wCustLst.ToList().ForEach(s => _custBetRtList.Add(new Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranModel() { wAgentCodeIn = s.AgentCodeIn, wCustomerRID = s.CustomerID }));
                            }
                            if (_custPhoto != null && _custPhoto.wPhotoLst != null && _custPhoto.wPhotoLst.Count() != 0) {
                                _custPhoto.wPhotoLst.ToList().ForEach(s => _rtn.PhotoList.Add(new OPAPI_GetOpsCustPhoto() { Photo = s.Photo }));
                            }

                        }

                        if (_custBetRtList != null && _custBetRtList.Count() > 0) {
                            string _msg = string.Empty;
                            Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt _betTranRt = new Data.WS_OPDB.OPAPI_GetOpsCustBlackList_BetTranRt();
                            _betTranRt.pLst = _custBetRtList.ToArray();
                            var _betTranResultLst = _webApiInfo.OPAPI_GetOpsCustBlackList_BetTran(_betTranRt, ref _msg);
                            if (_betTranResultLst != null && _betTranResultLst.Count() > 0) {
                                _betTranResultLst.ForEach(s => _rtn.BetTranList.Add(new OPAPI_GetOpsBetTran() { Index = s.wRowId, WinLoss = s.wWinLoss, Capital = s.wCapital, Date = s.wCurDateTime ?? DateTime.Now, Multiply = s.wMutiplyPercentage, OccupiedRatio = s.wOperateCompPortionRemark, RefNo = s.wRefNo, Rolling = s.wRolling }));
                            }
                        }


                        //_webApiInfo.OPAPI_GetOpsCustBlackList_BetTran()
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
        public string GetList(ListRt pRt) {

            return pRt.AgentCodeIn;
        }
    }
}
