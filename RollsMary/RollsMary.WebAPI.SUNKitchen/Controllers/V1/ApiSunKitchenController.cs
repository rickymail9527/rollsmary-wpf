using RollsMary.WebAPI.SUNKitchen.DataContext;
using RollsMary.WebAPI.SUNKitchen.Helper;
using RollsMary.WebAPI.SUNKitchen.Models;
using System;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUNKitchen.Controllers.V1 {
    public class ApiSunKitchenController : ApiController {
        //write db
        public string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        //readonly db
        public string __cs_API = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;

        [HttpGet]
        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        // 1.1 喜好表Active Option  只需要食的部份, preferenceCd = 02樹
        [HttpPost]
        public JsonResult<GetPreferenceOptionListRp> GetPreferenceOptionList() {
            var _rp = new GetPreferenceOptionListRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                using (var _dc = new SUNKitchenDataContext(__cs_API)) {
                    var _result = _dc.SUNKitchen_GetPreferenceOptionLst().ToArray();

                    _rp.wLst = _result?.Select(item => new PreferenceOptionData {
                        RowID = item.RowID,
                        wPreferenceCd = item.wPreferenceCd,
                        wParentCd = item.wParentCd,
                        wIsTextInput = item.wIsTextInput,
                        wAcceptMultiple = item.wAcceptMultiple,
                        wIsOthers = item.wIsOthers,
                        wCName = item.wCName,
                        wEName = item.wEName,
                        wSeqNo = item.wSeqNo,
                        wLevel = item.wLevel
                    }).ToArray();
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.2 獲取設定有值的喜好
        [HttpPost]
        public JsonResult<GetAgentPreferenceRp> GetAgentPreference(GetAgentPreferenceRt pRt) {
            var _rp = new GetAgentPreferenceRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (pRt != null) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);

                    using (var _dc = new SUNKitchenDataContext(__cs_API)) {
                        var _result = _dc.SUNKitchen_GetAgentPreference(pRt.pRelateTable, pRt.pRelateRid, ref _errCode, ref _errMsg).ToArray();

                        _rp.wCode = _errCode.GetValueOrDefault();
                        _rp.wMessage = _errMsg;
                        _rp.wLst = _result.Select(item => new GetAgentPreferenceRp.PreferenceData {
                            wPreferenceCd = item.wPreferenceCd,
                            wValue = item.wValue
                        }).ToArray();
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.3 設定喜好 （只需放入有變動的部份）
        [HttpPost]
        public JsonResult<SetAgentPreferenceRp> SetAgentPreference(SetAgentPreferenceRt pRt) {
            var _rp = new SetAgentPreferenceRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (pRt != null) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);
                    var _xml = pRt.wPreferenceLst == null ? null : Xml.Serializer(pRt.wPreferenceLst);

                    using (var _dc = new SUNKitchenDataContext(__cs)) {
                        var _result = _dc.SUNKitchen_SetAgentPreference(pRt.pRelateTable, pRt.pRelateRid, pRt.pUpdBy, string.IsNullOrWhiteSpace(_xml) ? null : XElement.Parse(_xml), ref _errCode, ref _errMsg).ToArray();

                        _rp.wCode = _errCode.GetValueOrDefault();
                        _rp.wMessage = _errMsg;
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.4 獲取取得相關戶口的授權人資料
        [HttpPost]
        public JsonResult<GetAuthByAgentRp> GetAuthByAgent(GetAuthByAgentRt pRt) {
            var _rp = new GetAuthByAgentRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (pRt != null) {
                    var _errMsg = string.Empty;
                    var _errCode = default(int?);

                    SUNKitchen_GetAuthByAgentResult[] _lst = null;

                    using (var _dc = new SUNKitchenDataContext(__cs_API)) {
                        _lst = _dc.SUNKitchen_GetAuthByAgent(pRt.pAgentCode, ref _errCode, ref _errMsg).ToArray();
                    }

                    _rp.wCode = _errCode.GetValueOrDefault();
                    _rp.wMessage = _errMsg;

                    if (string.IsNullOrWhiteSpace(_errMsg)) {
                        var _agentSerializer = new XmlSerializer(typeof(AgentData));
                        var _identitySerializer = new XmlSerializer(typeof(AgentIdentityData));
                        var _authSerializer = new XmlSerializer(typeof(AuthData));

                        var _agentLst = _lst?.Where(item => item.wType == "AGENT").Select(item => {
                            return (AgentData)_agentSerializer.Deserialize(new StringReader(item.wData));
                        }).ToArray();

                        var _identityLst = _lst?.Where(item => item.wType == "AGENTIDENTITY").Select(item => {
                            return (AgentIdentityData)_identitySerializer.Deserialize(new StringReader(item.wData));
                        }).ToArray();

                        var _authLst = _lst?.Where(item => item.wType == "AUTH").Select(item => {
                            return (AuthData)_authSerializer.Deserialize(new StringReader(item.wData));
                        }).ToArray();

                        if (_agentLst?.Length > 0) {
                            _rp.wAgentData = _agentLst.First();
                            _rp.wAgentData.wAgentIdentityLst = _identityLst;
                            _rp.wAgentData.wAuthLst = _authLst;
                        }
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }

        // 1.5 獲取相關授權人的照片, 以Base64的方式回傳
        [HttpPost]
        public JsonResult<GetAuthImageRp> GetAuthImage(GetAuthImageRt pRt) {
            var _rp = new GetAuthImageRp() {
                wCode = 0,
                wMessage = string.Empty
            };

            try {
                if (pRt != null) {
                    SUNKitchen_GetAuthImageResult[] _lst = null;

                    using (var _dc = new SUNKitchenDataContext(__cs_API)) {
                        _lst = _dc.SUNKitchen_GetAuthImage(pRt.pAgentCodeIn).ToArray();
                    }

                    if (_lst?.Length > 0) {
                        var _imgData = _lst.First().wImageData.ToArray();
                        _rp.wAuthImage = new AuthImageData { wData = Convert.ToBase64String(_imgData) };
                    }
                }
            } catch (Exception e) {
                _rp.wCode = 999;
                _rp.wMessage = e.Message;
            }

            return Json(_rp);
        }
    }
}
