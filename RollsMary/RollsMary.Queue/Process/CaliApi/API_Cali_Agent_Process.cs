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
        public void ProcessCaliApiAgent(object data) {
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
                    ApiAgent _apiAgentData = new ApiAgent();

                    //get mAgent
                    GetAgentByRowID_QueueResult _agent = __info.GetAgentByRowID_Queue(_apiLog.wReferRID);
                    if (_agent != null) {
                        ApiUtil.CopyClassProperties(_agent, _apiAgentData, true);
                        _param.pLineGrp = _agent.wLineGrp;
                        _param.pCompNo = _agent.wCompNo;
                        _param.pCageCodeIn = _agent.wCageCodeIn;

                        //Photo
                        List<GetDocumentByRefRid_QueueResult> _agentPhoto = __info.GetDocumentByRefRid(_apiLog.wReferRID, FileCategory.AGENT.ToString());
                        if (_agentPhoto != null && _agentPhoto.Count > 0) {
                            GetDocumentByRefRid_QueueResult _agentPhotoApp = _agentPhoto.Where(x => x.wType == FileType.APPLICATION.ToString()).FirstOrDefault();
                            GetDocumentByRefRid_QueueResult _agentPhotoID = _agentPhoto.Where(x => x.wType == FileType.ID.ToString()).FirstOrDefault();
                            GetDocumentByRefRid_QueueResult _agentPhotoPassport = _agentPhoto.Where(x => x.wType == FileType.PASSPORT.ToString()).FirstOrDefault();
                            GetDocumentByRefRid_QueueResult _agentPhotoPhoto = _agentPhoto.Where(x => x.wType == FileType.PHOTO.ToString()).FirstOrDefault();
                            GetDocumentByRefRid_QueueResult _agentPhotoSignature = _agentPhoto.Where(x => x.wType == FileType.SIGNATURE.ToString()).FirstOrDefault();
                            _apiAgentData.wPhoto = (_agentPhotoPhoto != null) ? Convert.ToBase64String(_agentPhotoPhoto.wFileData.ToArray()) : string.Empty;
                            _apiAgentData.wIDCopy = (_agentPhotoID != null) ? Convert.ToBase64String(_agentPhotoID.wFileData.ToArray()) : string.Empty;
                            _apiAgentData.wPassport = (_agentPhotoPassport != null) ? Convert.ToBase64String(_agentPhotoPassport.wFileData.ToArray()) : string.Empty;
                            _apiAgentData.wAppForm = (_agentPhotoApp != null) ? Convert.ToBase64String(_agentPhotoApp.wFileData.ToArray()) : string.Empty;
                            _apiAgentData.wSignature = (_agentPhotoSignature != null) ? Convert.ToBase64String(_agentPhotoSignature.wFileData.ToArray()) : string.Empty;
                            _apiAgentData.wPhotoDt = (_agentPhotoPhoto != null) ? _agentPhotoPhoto.wUpdDt : null;
                            _apiAgentData.wIDCopyDt = (_agentPhotoID != null) ? _agentPhotoID.wUpdDt : null;
                            _apiAgentData.wPassportDt = (_agentPhotoPassport != null) ? _agentPhotoPassport.wUpdDt : null;
                            _apiAgentData.wAppFormDt = (_agentPhotoApp != null) ? _agentPhotoApp.wUpdDt : null;
                            _apiAgentData.wSignatureDt = (_agentPhotoSignature != null) ? _agentPhotoSignature.wUpdDt : null;
                        }
                        string _action = GetActionFromPostData(_apiLog.wPostData);
                        _postData = CreateFormattedPostRequest(ApiUtil.GetPostDataDictionary(JsonConvert.SerializeObject(_apiAgentData), _action));

                    }//end _agent !=null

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
