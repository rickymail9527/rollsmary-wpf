using Newtonsoft.Json;
using RollsMary.Queue.DataContext;
using RollsMary.Queue.Helper;
using RollsMary.Queue.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Web.Models;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessCaliApiCustomerPhoto(object data) {
            GetApiLogQueueResult _apiLog = data as GetApiLogQueueResult;
            //用于保存subMsg等信息, 用于HandleCaliResponseResult處理
            ApiCaliParamModel _param = new ApiCaliParamModel();
            string _res = string.Empty;
            string _postData = string.Empty;
            try {
                //Get Data & Post
                #region "Get Post Data"
                try {
                    //Get Post Data
                    ApiCustomerPhoto _apiCustomerPhoto = new ApiCustomerPhoto();
                    _apiCustomerPhoto.wRefRid = _apiLog.wReferRID ?? 0;
                    List<GetDocumentByRefRid_QueueResult> _custPhoto = __info.GetDocumentByRefRid(_apiLog.wReferRID, FileCategory.AGENT.ToString());
                    if (_custPhoto != null && _custPhoto.Count > 0) {
                        GetDocumentByRefRid_QueueResult _custPhotoApp = _custPhoto.Where(x => x.wType == FileType.APPLICATION.ToString()).FirstOrDefault();
                        GetDocumentByRefRid_QueueResult _custPhotoID = _custPhoto.Where(x => x.wType == FileType.ID.ToString()).FirstOrDefault();
                        GetDocumentByRefRid_QueueResult _custPhotoPassport = _custPhoto.Where(x => x.wType == FileType.PASSPORT.ToString()).FirstOrDefault();
                        GetDocumentByRefRid_QueueResult _custPhotoPhoto = _custPhoto.Where(x => x.wType == FileType.PHOTO.ToString()).FirstOrDefault();
                        GetDocumentByRefRid_QueueResult _custPhotoSignature = _custPhoto.Where(x => x.wType == FileType.SIGNATURE.ToString()).FirstOrDefault();
                        _apiCustomerPhoto.wPhoto = (_custPhotoPhoto != null) ? Convert.ToBase64String(_custPhotoPhoto.wFileData.ToArray()) : string.Empty;
                        _apiCustomerPhoto.wIDCopy = (_custPhotoID != null) ? Convert.ToBase64String(_custPhotoID.wFileData.ToArray()) : string.Empty;
                        _apiCustomerPhoto.wPassport = (_custPhotoPassport != null) ? Convert.ToBase64String(_custPhotoPassport.wFileData.ToArray()) : string.Empty;
                        _apiCustomerPhoto.wAppForm = (_custPhotoApp != null) ? Convert.ToBase64String(_custPhotoApp.wFileData.ToArray()) : string.Empty;
                        _apiCustomerPhoto.wPhotoDt = _custPhotoPhoto.wUpdDt;
                        _apiCustomerPhoto.wIDCopyDt = _custPhotoID.wUpdDt;
                        _apiCustomerPhoto.wPassportDt = _custPhotoPassport.wUpdDt;
                        _apiCustomerPhoto.wAppFormDt = _custPhotoApp.wUpdDt;

                        string _action = GetActionFromPostData(_apiLog.wPostData);
                        _postData = CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiCustomerPhoto), _action));

                    }

                }//end  Get Post Data
                catch (Exception _ex) {
                    WriteEventLog(_ex.Message);
                }
                #endregion

                if (!string.IsNullOrEmpty(_postData)) {
                    _apiLog.wPostData = _postData;
                }

                //post
                _res = PostDataToRESTSimple(_apiLog.wQueryStr, _apiLog.wPostData + (string.IsNullOrEmpty(_apiLog.wPostData) ? "" : "&fromRollexSVC=1&" + "actionDatetime=" + _apiLog.wCurDateTime.Value.ToString(ConstantString.STR_DATETIME)));
                _apiLog.wResponse = _res;

                WriteTestLog(LogSourceType.ApiResult, _res);

                //handler res
                HandleCaliResponseResult(_res, ref _apiLog, ref _param);

                _apiLog.wUpdDt = DateTime.UtcNow.AddHours(8);

            }
            catch (Exception _ex) {
                _apiLog.wFailCnt = _apiLog.wFailCnt + 1;
                _apiLog.wResponse = QueueUtil.GetPostExceptionResponse(_res, _ex);
                WriteTestLog("Enhandled Exception: [" + _apiLog.wApiName + "]" + _apiLog.wResponse);
            }

            //send email
            HandleCaliSendEmail(_apiLog, _res);

            //Log
            string _newResponse = QueueUtil.GetCaliUpdateLogResponse(_param.pSubMsg, _apiLog.wResponse);
            __info.UpdateApiLog(_apiLog);

        }
    }
}
