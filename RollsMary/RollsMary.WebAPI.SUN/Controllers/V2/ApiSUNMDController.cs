using RollsMary.WebAPI.SUN.DataContext.SUNMDDataContext;
using RollsMary.WebAPI.SUN.Models.V2;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V2 {
    public class ApiSUNMDController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpPost]
        public string GetVersion() {
            return "V1";
        }

        #region 投訴/需求
        // 1.1
        [HttpPost]
        public JsonResult<GetComplaintRequestListRp> GetComplaintRequestList([FromBody]GetComplaintRequestListRt pRt) {
            var _rp = new GetComplaintRequestListRp();

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;
                var _lst = default(SUNMD_GetComplaintRequestListV2Result[]);

                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetComplaintRequestListV2(pRt?.pADAccount, pRt?.pIncludeReaded?.FirstOrDefault(), ref _errCode, ref _errMsg).ToArray();
                }

                if (_lst?.Length > 0) {
                    var _result = $"<{nameof(GetComplaintRequestListRp)}>{_lst[0].wValue.ToString()}</{nameof(GetComplaintRequestListRp)}>";

                    var _serializer = new XmlSerializer(typeof(GetComplaintRequestListRp));
                    _rp.wResult = ((GetComplaintRequestListRp)_serializer.Deserialize(new StringReader(_result))).wResult;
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

        // 1.2
        [HttpPost]
        public JsonResult<GetAssistantMonitorSummaryRp> GetAssistantMonitorSummary([FromBody]GetAssistantMonitorSummaryRt pRt) {
            var _rp = new GetAssistantMonitorSummaryRp();

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;
                var _lst = default(SUNMD_GetAssistantMonitorSummaryV2Result[]);
                var _xe = default(XElement);

                if (pRt?.pRequestFigureLst?.Count > 0) {
                    var _str = string.Join("", pRt.pRequestFigureLst.Where(item => !string.IsNullOrWhiteSpace(item)).Distinct().Select(item => $"<Record wFunction=\"{item}\"/>"));

                    _xe = XElement.Parse($"<DataSet>{_str}</DataSet>");
                }

                using (var _dc = new SUNMDDataContext(__cs_API)) {
                    _lst = _dc.SUNMD_GetAssistantMonitorSummaryV2(pRt?.pADAccount, _xe, ref _errCode, ref _errMsg).ToArray();
                }

                if (_lst?.Length > 0) {
                    _rp.wResult = _lst?.Select(item => new GetAssistantMonitorSummaryModel {
                        wFunction = item.wFunction,
                        wCount = item.wCount
                    }).ToArray();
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

        // 1.3
        [HttpPost]
        public JsonResult<SetUserReadRecordRp> SetUserReadRecord([FromBody]SetUserReadRecordRt pRt) {
            var _rp = new SetUserReadRecordRp();

            try {
                var _errCode = default(int?);
                var _errMsg = string.Empty;
                var _xe = default(XElement);

                if (pRt?.pReadRecordLst?.Length > 0) {
                    var _str = string.Join("", pRt.pReadRecordLst.Select(item => {
                        using (var _ms = new MemoryStream()) {
                            var _ns = new XmlSerializerNamespaces() { };
                            _ns.Add("", ""); // 刪掉命名
                            var _xml = new XmlSerializer(typeof(UserReadRecordModel));
                            //序列化对象  
                            _xml.Serialize(_ms, item, _ns);
                            _ms.Position = 0;
                            using (var _sr = new StreamReader(_ms)) {
                                // 不要xml的頭
                                return XElement.Parse(_sr.ReadToEnd()).ToString();
                            }
                        }
                    }));

                    _xe = XElement.Parse($"<DataSet>{_str}</DataSet>");
                }

                using (var _dc = new SUNMDDataContext(__cs)) {
                    _dc.SUNMD_SetAssistantMonitorReadRecordV2(pRt?.pADAccount, pRt?.pReadAll?.FirstOrDefault(), _xe, ref _errCode, ref _errMsg).ToArray();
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
