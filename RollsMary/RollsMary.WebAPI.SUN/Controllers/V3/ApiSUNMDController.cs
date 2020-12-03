using RollsMary.WebAPI.SUN.DataContext.SUNMDDataContext;
using RollsMary.WebAPI.SUN.Helper;
using RollsMary.WebAPI.SUN.Models.V3;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V3 {
    public class ApiSUNMDController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V3";
        }

        #region 投訴/需求
        // 1.1
        [HttpPost]
        public JsonResult<GetComplaintRequestListRp> GetComplaintRequestList([FromBody]GetComplaintRequestListRt pRt) {
            var _rp = new GetComplaintRequestListRp();

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;
                var _lst = default(SUNMD_GetComplaintRequestListV3Result[]);

                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetComplaintRequestListV3(pRt == null ? null : XElement.Parse(Xml.Serializer(pRt)), pRt?.pPageSize, pRt?.pPageNum, ref _errCode, ref _errMsg).ToArray();
                }

                if (_lst?.Length > 0) {
                    var _result = _lst[0].wValue.ToString();

                    var _serializer = new XmlSerializer(typeof(GetComplaintRequestListResult));
                    _rp.wResult = ((GetComplaintRequestListResult)_serializer.Deserialize(new StringReader(_result)));
                    _rp.wResult.wLst = _rp.wResult.wLst?.OrderByDescending(item => item.wUpdDt).ToArray();
                }

                _rp.wCode = _errCode.GetValueOrDefault();
                _rp.wSuccess = _errCode == 0;
                _rp.wMessage = _errMsg;
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wSuccess = false;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
        #endregion
    }
}