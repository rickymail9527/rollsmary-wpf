using RollsMary.Share;
using RollsMary.WebAPI.SUN.DataContext;
using RollsMary.WebAPI.SUN.Models;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNMDController : ApiController {
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {

            return "V1";

        }

        [HttpPost]
        public JsonResult<GetAgentFollowListRp> GetAgentFollowList([FromBody] GetAgentFollowListRt pRt) {
            GetAgentFollowListRp _rp = new GetAgentFollowListRp();
            _rp.wLst = new List<AgentFollowListDataModel>();
            List<SUNMD_GetAgentFollowListResult> _lst = new List<SUNMD_GetAgentFollowListResult>();

            if (string.IsNullOrEmpty(pRt.pUserID)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    using (SUNMDDataContext _dc = new SUNMDDataContext(__cs)) {
                        _lst = _dc.SUNMD_GetAgentFollowList(pRt.pUserID).ToList();
                    }
                    if (_lst.Any()) {
                        _lst.ForEach(e => _rp.wLst.Add(e.CastWithPropertyNames<AgentFollowListDataModel>()));
                    }
                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }

        [HttpPost]
        public JsonResult<CheckAccessRightByUserRp> CheckAccessRightByUser([FromBody] CheckAccessRightByUserRt pRt) {
            CheckAccessRightByUserRp _rp = new CheckAccessRightByUserRp();

            if (string.IsNullOrEmpty(pRt.pUserID)) {
                _rp.wCode = 1000;
                _rp.wSuccess = false;
                _rp.wMessage = "ERR_REQUIRED_ATTR_MISSING";
            } else {
                try {
                    if (pRt.pCheckAgentList.Any()) {
                        // Temp set all agent is allow access.
                        _rp.wResult.wAccessList = pRt.pCheckAgentList;

                    }
                    _rp.wCode = 0;
                    _rp.wSuccess = true;
                    _rp.wMessage = "";

                } catch (Exception _ex) {
                    _rp.wCode = 999;
                    _rp.wSuccess = false;
                    _rp.wMessage = _ex.Message;
                }
            }
            return Json(_rp);
        }
    }
}