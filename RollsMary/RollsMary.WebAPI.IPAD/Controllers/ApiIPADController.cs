using RollsMary.Data.Infos.WebApi;
using RollsMary.Data.RequestModels.WebApi;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.IPAD.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web.Http;

namespace RollsMary.WebAPI.IPAD.Controllers
{
    public class ApiIPADController : ApiController
    {
        WebApiInfo _webApiInfo = new WebApiInfo();
        private string __errMsg = string.Empty;

        public ApiIPADController() {

        }

        [HttpPost]
        [ActionName("ProcessLogin")]
        public IPAD_LoginResult ProcessLogin(UserLoginRt pRt) {
            IPAD_LoginResult _rtn = new IPAD_LoginResult();
            string _msg = "";
            try {
                if (string.IsNullOrEmpty(pRt.pUser) || (string.IsNullOrEmpty(pRt.pPassword) && string.IsNullOrEmpty(pRt.pDomain)))
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());

                var _r = _webApiInfo.ProcessLogin(pRt, ref _msg);

                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rtn.data = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;


            } catch (RequestException _re) {
                //string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                //if (string.IsNullOrWhiteSpace(_re.errorLog))
                //    _exParam += ",@ip=" + _re.errorLog;
                //AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UserLogin", _re, _exParam);
                _rtn.wMsg = _re.Message;
                _rtn.wSuccess = false;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("GetSysTable")]
        public IPAD_SysTableLst GetSysTable() {
            IPAD_SysTableLst _rtn = new IPAD_SysTableLst();
            string _msg = "";
            try {
                var _r = _webApiInfo.GetSysTable(ref _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rtn.data = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            }  catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("GetLookUp")]
        public IPAD_LookUpLst GetLookUp() {
            IPAD_LookUpLst _rtn = new IPAD_LookUpLst();
            string _msg = "";
            try {
                var _r = _webApiInfo.GetLookUp(ref _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rtn.data = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("GetFloorPlan")]
        public IPAD_FloorPlanLst GetFloorPlan(GetFloorPlanRt pRt) {
            IPAD_FloorPlanLst _rtn = new IPAD_FloorPlanLst();
            string _msg = "";
            try {
                var _r = _webApiInfo.GetFloorPlan(pRt, ref _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rtn.data = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("GetFloorPlanBackground")]
        public IPAD_FloorPlanBackgroundInfo GetFloorPlanBackground(int pCompNo) {
            IPAD_FloorPlanBackgroundInfo _rtn = new IPAD_FloorPlanBackgroundInfo();
            string _msg = "";
            try {
                var pRt = new IPAD_GetDocumentByCategoryTypeRt() {
                    pCategory = FileCategory.FLOOR_PLAN.ToString(),
                    pRefRID = pCompNo,
                    pType = FileType.PHOTO.ToString()
                };
                var _r = _webApiInfo.GetDocumentByCategoryType(pRt, ref _msg);
                
                if (_r.Count > 0) {
                    _rtn.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                    _rtn.wByteFileLst.Add(_r[0].wFileData.ToArray());
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("SetCustWinLoss")]
        public IPAD_SetCustWinLossInfo SetCustWinLoss(SetCustWinLossRt pRt) {
            IPAD_SetCustWinLossInfo _rtn = new IPAD_SetCustWinLossInfo();
            string _msg = "";
            int? _code = 0;
            try {
                var _r = _webApiInfo.SetCustWinLoss(pRt, ref _code, ref _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    _rtn.RowId = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }

        [HttpPost]
        [ActionName("SetFloorPlanSeat")]
        public WsMsg SetFloorPlanSeat(SetFloorPlanSeatRt pRt) {
            WsMsg _rtn = new WsMsg();
            string _msg = "";
            int? _code = 0;
            try {
                var _r = _webApiInfo.SetFloorPlanSeat(pRt, ref _code, ref _msg);
                if (_msg.Equals(ResultMsg.OK.ToString())) {
                    //_rtn.RowId = _r;
                }
                _rtn.wMsg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wSuccess = true;
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }

            return _rtn;
        }
    }
}
