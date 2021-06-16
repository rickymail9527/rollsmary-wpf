using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Share;
using RollsMary.Share.Models;
using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DataContext.SUNDataContext;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiSUN.RequestModels;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Web.Http;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.Controllers.V1 {
    public class ApiSUNHRController : ApiController {
        private string __errMsg = string.Empty;

        public static string __cs = ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryConnectionString"].ConnectionString;
        public static string __cs_rpt = ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryRptConnectionString"].ConnectionString;
        public static string __cs_api = ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["RollsMaryApiConnectionString"].ConnectionString;
        public static string __cs_sunerp = ConfigurationManager.ConnectionStrings["SUNERPConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPConnectionString"].ConnectionString;
        public static string __cs_api_sunerp = ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPApiConnectionString"].ConnectionString;
        public static string __cs_rpt_sunerp = ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"] == null ? "" : ConfigurationManager.ConnectionStrings["SUNERPRptConnectionString"].ConnectionString;


        public SUNDataContext _dc = new SUNDataContext(__cs);
        public SUNDataContext _dc_api = new SUNDataContext(__cs_api);
        public SUNDataContext _dc_api_sunerp = new SUNDataContext(__cs_api_sunerp);
        public SUNDataContext _dc_rpt_sunerp = new SUNDataContext(__cs_rpt_sunerp);

        public SUN_SUNERPDataContext _dc_sun_sunerp = new SUN_SUNERPDataContext(__cs_sunerp);
        public SUN_SUNERPDataContext _dc_api_sun_sunerp = new SUN_SUNERPDataContext(__cs_api_sunerp);
        public SUN_SUNERPDataContext _dc_rpt_sun_sunerp = new SUN_SUNERPDataContext(__cs_rpt_sunerp);

        #region 2020-03-16 OP #37134,新增API 同步人事系統資料
        //2020-03-16 OP #37134,新增API 同步人事系統資料 
        [HttpPost]
        public RequestRtn SetBlackList(SetBlackListListRt _rt) {
            RequestRtn _rtn = new RequestRtn();
            string __errMsg = String.Empty;
            int? __errCode = 0;
            string _pBaseJson = string.Empty;
            string _pJson = string.Empty;
            bool _isValid = true;
            string _docName = string.Empty;
            string _image = string.Empty;
            try {
                if (_rt == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                    _isValid = false;

                } else if (_rt != null && _rt.Lst.Count == 0) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing parameter";
                    _isValid = false;
                }
                if (_isValid) {
                    BaseJsonModel _baseJsonModel = new BaseJsonModel() {
                        TestMode = "",
                        NonceToken = "",
                        LastUpdDT = ""
                    };

                    List<BlackListListData> _BlackListListData = new List<BlackListListData>();

                    foreach (var _item in _rt.Lst) {
                        _BlackListListData.Add(new BlackListListData() {
                            RefRID = _item.RefRID,
                            BlackListName = _item.BlackListName,
                            BlackListTransliterate = _item.BlackListTransliterate,
                            Nationality = _item.Nationality,
                            BirthDate = _item.BirthDate,
                            IDTypeName = _item.IDTypeName,
                            IDNo = _item.IDNo,
                            ProhibitEndDate = (_item.ProhibitEndDate == "permanent") ? "2099-12-31" : _item.ProhibitEndDate,
                            RecordState = _item.RecordState,
                            RecStatus = _item.RecStatus,
                            Remark = _item.Remark

                        });
                    }
                    _pBaseJson = JsonConvert.SerializeObject(_baseJsonModel);
                    _pJson = JsonConvert.SerializeObject(_BlackListListData);
                    List<SUN_SetBlackListResult> _resultLst = _dc_sun_sunerp.SUN_SetBlackList(_pBaseJson, _pJson, 10, 'Y', ref __errCode, ref __errMsg).ToList();
                    //保存圖片
                    if (__errCode == 0) { //Save 黑名單成功， 才Save圖片
                        if (_resultLst.Any() && _resultLst.Count > 0) {
                            foreach (var item in _resultLst) {
                                _docName = _rt.Lst.Where(s => s.RefRID == item.RefRID).FirstOrDefault().BlackListName;
                                _image = _rt.Lst.Where(s => s.RefRID == item.RefRID).FirstOrDefault().ImageData;
                                if (!string.IsNullOrEmpty(_image)) {
                                    GetDocumentResult docResult = new GetDocumentResult() {
                                        RowID = 0,
                                        wStatus = 'A',
                                        wUpdDt = DateTime.UtcNow.AddHours(8),
                                        wUpdBy = 0,
                                        wType = "PHOTO",
                                        wRefTable = "BlackList",
                                        wRefRID = Convert.ToInt64(item.RowID),
                                        wDocName = _docName,
                                        wDocExt = "jpg",
                                        wSizeType = 'O',
                                        wCategory = "",
                                        wDesc = "",
                                        wCompNo = 10,
                                        wCageCodeIn = "1000000001"
                                    };

                                    SetDocumentRt pSetDocumentRt = new SetDocumentRt() {
                                        pByteFile = Convert.FromBase64String(_image),
                                        bActionType = 'I'
                                    };

                                    pSetDocumentRt.pDocumentModel = new List<GetDocumentResult>();
                                    pSetDocumentRt.pDocumentModel.Add(docResult);

                                    var _guid = string.IsNullOrEmpty(pSetDocumentRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault()) ? Share.Global.Func.GenGuid("DOC") : pSetDocumentRt.pDocumentModel.Select(s => s.wGuid).FirstOrDefault();
                                    pSetDocumentRt.pDocumentModel.ForEach(m => m.wGuid = _guid);

                                    XElement pXML = null;
                                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pSetDocumentRt.pDocumentModel).InnerXml;

                                    pXML = XElement.Parse(_pXMLStr);
                                    List<SetDocumentWithThumbnailResult> _rtnLst = _dc_sun_sunerp.SetDocumentWithThumbnail(pXML, pSetDocumentRt.bActionType, 10, pSetDocumentRt.pByteFile, Utils.ResampleJPG(pSetDocumentRt.pByteFile, 750), Utils.ResampleJPG(pSetDocumentRt.pByteFile, 75), 'N', pSetDocumentRt.bNonceToken, ref __errCode, ref __errMsg).ToList();
                                }
                            }
                        }
                    }
                    if (__errCode != 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += __errMsg;
                    } else {

                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }
            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
        #endregion
    }
}
