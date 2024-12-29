//using RollsMary.Data.Infos.Core;

using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.UpdateClientContext;
using RollsMary.Data.Infos.UpdateClient;
using RollsMary.Data.RequestModels.UpdateClient;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Wcf.ExtendProcess;
//using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.ResponseModels.UpdateClient;
using System;
using System.Collections.Generic;
using System.IO;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollsMaryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollsMaryService.svc or RollsMaryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public partial class UpdateClientService : Interfaces.IUpdateClientService {

        public string GetEndPointByCageCodeIn(string pCageCodeIn) {
            GetEndPointByCageCodeInResult _endPointData = new GetEndPointByCageCodeInResult();
            string _rtnEndPointAddress = "";
            string _msg = "";
            try {
                UpdateClientInfo _info = new UpdateClientInfo();
                _endPointData = _info.GetEndPointByCageCodeIn(pCageCodeIn, ref _msg);

                _rtnEndPointAddress = _endPointData.wValue;

                if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP01"] != null && _endPointData.wLocationGrp == "philip01") {
                    _rtnEndPointAddress = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP01"].ToString();
                }
                else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP02"] != null && _endPointData.wLocationGrp == "philip02") {
                    _rtnEndPointAddress = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_PHILIP02"].ToString();
                }
                else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_VIET01"] != null && _endPointData.wLocationGrp == "viet01") {
                    _rtnEndPointAddress = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_VIET01"].ToString();
                }
                else if (System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_DEFAULT"] != null) {
                    _rtnEndPointAddress = System.Configuration.ConfigurationManager.AppSettings["UPDATE_ENDPOINT_DEFAULT"].ToString();
                }

                //_rtn.ErrCode = _ErrCode;
                //_rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                //_rtn.wGuid = _pGuid;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtnEndPointAddress;
        }

        public CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt) {
            CheckUpdateAppFileRp _rp = new CheckUpdateAppFileRp();
            string _msg = String.Empty;

            try {
                FileServerHelper fileServerHelper = new FileServerHelper();
                Dictionary<string, FileInfoModel> fileDateTimeDict = new Dictionary<string, FileInfoModel>();
                Dictionary<string, FileInfo> fileInfoDict = new Dictionary<string, FileInfo>();


                GetSysTable_ByItemCode_UpdateClientResult _sysTableData = new GetSysTable_ByItemCode_UpdateClientResult();
                UpdateClientInfo _info = new UpdateClientInfo();
                if (pRt.wFolderName == "RollsMary") {
                    _sysTableData = _info.GetSysTable_ByItem_UpdateClient("UPDATE_ALL_ROLLSMARY", ref _msg);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
                else {
                    _sysTableData = _info.GetSysTable_ByItem_UpdateClient("UPDATE_ALL_TOOLS", ref _msg);
                    _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                }
                string _IsUpdateAll = "N";
                if (_sysTableData != null)
                    _IsUpdateAll = _sysTableData.wValue;
                Dictionary<string, byte[]> byteFileDict = fileServerHelper.CheckUpdateFileFromFileServer(pRt.wFileInfoDict, pRt.wFolderName, _IsUpdateAll, ref fileDateTimeDict, ref fileInfoDict);
                _rp.wLst = new Dictionary<string, byte[]>();
                _rp.wLst = byteFileDict;
                _rp.wFileDateTimeDict = fileDateTimeDict;
                _rp.wFileInfoDict = fileInfoDict;
                _rp.msg = "OK";
            }
            catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string RefreshProcessToken(DateTime pStartDate, int pExpireDays = 30) {
            var result = new RefreshProcessTokenResult();
            var pRt = new RefreshProcessTokenRt();
            var token = string.Empty;
            var pMsg = string.Empty;
            try {
                var info = new UpdateClientInfo();
                var tokenHelper = new ProcessTokenHelper();
                DateTimeOffset utcDate = pStartDate.ToUniversalTime();
                token = tokenHelper.GenerateToken(utcDate, pExpireDays);
                pRt.pProcessToken = token;
                pRt.pSerialNumber = utcDate.ToUnixTimeSeconds();
                result = info.RefreshProcessToken(pRt, ref pMsg);
                token = result.ProcssToken;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return token;
        }

        public GetProcessTokenRp GetProcessToken() {
            var rp = new GetProcessTokenRp();
            var pMsg = string.Empty;
            try {
                var info = new UpdateClientInfo();
                var result = info.GetProcessToken(ref pMsg);
                rp.wDBSysDateTime = result.DBSysDateTime;
                rp.wProcessToken = result.ProcssToken;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return rp;
        }

        public string ValidateToken(string token) {
            var tokenHelper = new ProcessTokenHelper();
            var payload = tokenHelper.DecrypteToken(token);
            return JsonConvert.SerializeObject(payload);
           
        }

        public int CheckExpireDays() {
            int expireDays = 0;
            var pMsg = string.Empty;
            try {
                var info = new UpdateClientInfo();
                var result = info.GetProcessToken(ref pMsg);
                var tokenHelper = new ProcessTokenHelper();
                var payload = tokenHelper.DecrypteToken(result.ProcssToken);
                var startDate = DateTimeOffset.Parse(payload["StartDate"].ToString());
                var dueDate = DateTimeOffset.Parse(payload["DueDate"].ToString());
                var currentDate = DateTimeOffset.UtcNow.ToUniversalTime();
                int remainDays;
                if (currentDate.CompareTo(startDate) < 0 || currentDate.CompareTo(result.DBSysDateTime.ToUniversalTime()) < 0) {
                    expireDays = -10;
                }
                else if (currentDate.CompareTo(dueDate) > 0) {
                    expireDays = currentDate.Subtract(dueDate).Days;
                    expireDays = expireDays == 0 ? -1 : expireDays;
                }
                else {
                    remainDays = dueDate.Subtract(currentDate).Days;
                }
            }
            catch (Exception ex) {
                throw new Exception(ex.Message);
            }
            return expireDays;
        }
    }
}
