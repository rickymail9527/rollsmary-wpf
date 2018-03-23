using System;
using System.Collections.Generic;
using System.Web.Http;
using RollsMary.WebAPI.TG.Models;

//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.RequestModels.WebApi;
using Newtonsoft.Json;
using System.Linq;
using System.Xml.Linq;
using AcsFabric.Data.Helper;

using RollsMary.WebAPI.TG.Service;
using RollsMary.WebAPI.TG.Models;
using RollsMary.WebAPI.TG.DataContext;

namespace RollsMary.WebAPITG.Controllers.V1 {

    public class ApiTGController : ApiController {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;
        private int? __errNo = 0;
        private string __msg = string.Empty;
        private int? __codeNo = 0;

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        //    1.1 Get Agent Balance
        [HttpPost]
        public TG_GetAgentBalLst GetAgentBal(TG_GetAgentBalRt _rp) {
            TG_GetAgentBalLst _rtn = new TG_GetAgentBalLst();
            List<TG_GetAgentBal> _list = new List<TG_GetAgentBal>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentId == null) {
                        _rtn.wMsgNo = 1;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentId;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentId);
                    if (_agentInfo.Count == 0) {
                        _rtn.wMsgNo = 3;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<TG_GetAgentBalResult> _resultLst = _webApiInfo.TG_GetAgentBal(_rp, ref __errMsg);

                        foreach (TG_GetAgentBalResult _m in _resultLst) {
                            _list.Add(new TG_GetAgentBal() {
                                //  AgentId = _m.wAgentCodeIn,
                                // Currency = _m.wCurrCode,
                                Status= _m.wStatus,
                                Amount = _m.wAmount,
                                RemainTime = _m.wRemainTime ?? 0                                
                            });
                        }
                        _rtn.data = _list;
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

        // 1.2 Get The Request ID  Remain Time (in Seconds)
        [HttpPost]
        public TG_GetRequestIDRemainTime GetRequestIDRemainTime(TG_GetRequestIDRemainTimeRt _rp) {
            TG_GetRequestIDRemainTime _rtn = new TG_GetRequestIDRemainTime();          
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.RequestId == null) {
                        _rtn.wMsgNo = 4;
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Request ID;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wMsgNo = 2;
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    TG_GetRequestIDRemainTimeResult _resultLst = _webApiInfo.TG_GetRequestIDRemainTime(_rp, ref __codeNo, ref __msg);
                    if (_resultLst != null) {
                        _rtn.RemainTime = _resultLst.wRemainTime ?? 0;
                        _rtn.wSuccess = true;
                        _rtn.wMsgNo = __codeNo ?? 0;
                        _rtn.wMsg = __msg;
                    } else {
                        _rtn.RemainTime = 0;
                        _rtn.wSuccess = false;
                        _rtn.wMsgNo = 998;
                        _rtn.wMsg += "No Record";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
    }
}
