using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {

    [Export(typeof(IUtilModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class UtilModel : IUtilModel {

        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public async Task<CheckProcessRp> CheckBeforeProcess(CheckBeforeProcessRt pRt) {
            CheckBeforeProcessRt rt = new CheckBeforeProcessRt();
            try {
                
                if (pRt != null) {
                    rt.wUserActionCode = AcsUtils.SHA1(pRt.wUserActionCode);
                    rt.wAction = pRt.wAction;
                    rt.wFormName = pRt.wFormName;
                }
                // this is sucessful eg:
                //rt.wUsrId = AcsShared.CurrentUser.wUsrId;
                //rt.wToken = AcsShared.CurrentUser.wToken;
                //rt.wCompNo = 0;
                //rt.wCageCodeIn = "";
                //rt.wInputDate = null;
                //rt.wInputShift = "";
                //rt.wCurrentUserRid = 1000000124;
                //rt.wGetTime_mUsr = null;
                //rt.wUpdDt = null;
                //rt.wNeedActionCode="N";
                //rt.wUserActionCode = "S/s1wpDiQPQPbCEWNwcnfoASyVY=";
                //rt.wUserLineGrp = "";
                //rt.wAction = "NEW";
                //rt.wEntry = "";
                //rt.wRecKey = "";
                //rt.wFormName = "ePopupOperateCompDtl";
                //rt.wAuthFunction = "";

                rt.wIp = "";
                rt.wUsrId = AcsShared.CurrentUser.wUsrId;
                rt.wToken = AcsShared.CurrentUser.wToken;
                DateTime _getTime_mUsr = DateTime.UtcNow.AddHours(8);

                //if (AcsShared.CurrentUser.wUpdDt != null) {
                //    _getTime_mUsr = (DateTime)__currentUser.wUpdDt;
                //}
                //DateTime? _getTime_vwActionCheck = null;
                //rt.wEntry = AcsShared.CurrentUser.wEntry
                //rt.wRecKey = AcsShared.CurrentUser.wRecKey;
                rt.wInputDate = AcsShared.LoginInfo.wInputDate;
                rt.wInputShift = AcsShared.LoginInfo.wInputShift;
                rt.wCompNo = AcsShared.LoginInfo.wCompNo;
                rt.wGetTime_mUsr = _getTime_mUsr;
                rt.wUpdDt = null;
                rt.wCageCodeIn = AcsShared.LoginInfo.wCageCodeIn ?? "";
                rt.wUserLineGrp = AcsShared.CurrentUser.wLineGrp ?? "";
                rt.wCurrentUserRid = AcsShared.CurrentUser.RowID;
                rt.wNeedActionCode = "Y";
                rt.wAuthFunction = rt.wAuthFunction ?? "";
                rt.wDelayTime = AcsShared.DelayTime;
                Task<CheckProcessRp> _task = _client.CheckBeforeProcessAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, rt);
                throw ex;
            }
        }

        public async Task<CheckProcessRp> CheckBeforeProcess(string fromName, string pUserActionCode, AcsPageAction pageAction
            , string pEntry = "", string pRecKey = "", string pAuthFunction = "") {
                CheckBeforeProcessRt rt = new CheckBeforeProcessRt();
            try {
                
                pUserActionCode = pUserActionCode.ToLower();
                rt.wUserActionCode = pUserActionCode;
                rt.wAction = pageAction.ToString().ToUpper();
                rt.wFormName = fromName;
                rt.wEntry = pEntry;
                rt.wRecKey = pRecKey;
                rt.wAuthFunction = pAuthFunction;

                rt.wIp = "";
                rt.wUsrId = AcsShared.CurrentUser.wUsrId;
                rt.wToken = AcsShared.CurrentUser.wToken;
                DateTime _getTime_mUsr = DateTime.UtcNow.AddHours(8);

                //if (AcsShared.CurrentUser.wUpdDt != null) {
                //    _getTime_mUsr = (DateTime)__currentUser.wUpdDt;
                //}
                //DateTime? _getTime_vwActionCheck = null;
                rt.wInputDate = AcsShared.LoginInfo.wInputDate;
                rt.wInputShift = AcsShared.LoginInfo.wInputShift;
                rt.wCompNo = AcsShared.CurrentUser.wCompNo;
                rt.wGetTime_mUsr = _getTime_mUsr;
                rt.wUpdDt = null;
                rt.wCageCodeIn = AcsShared.CurrentUser.wCageCodeIn ?? "";
                rt.wUserLineGrp = AcsShared.CurrentUser.wLineGrp ?? "";
                rt.wCurrentUserRid = AcsShared.CurrentUser.RowID;
                rt.wNeedActionCode = "Y";
                rt.wDelayTime = AcsShared.DelayTime;
                Task<CheckProcessRp> _task = _client.CheckBeforeProcessAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, rt);
                throw ex;
            }
        }

        public async Task<GetLookUpLstRp> GetLookUpLst(GetLookUpLstRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetLookUpLstRp> _task = _client.GetLookUpLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, rt);
                throw ex;
            }
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, wUsrId = AcsShared.CurrentUser.wUsrId, wIp = AcsShared.CurrentIp };
            try {
                _rt.wDelayTime = AcsShared.DelayTime;
                Task<GenAccessTokenRp> _task = _client.GenAccessTokenAsync(_rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(_rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, _rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, _rt);
                throw ex;
            }
        }

        public async Task<OnlyMsgRp> WriteErrorLog(WriteErrorLogRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<OnlyMsgRp> _task = _client.WriteErrorLogAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce, rt);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex, rt);
                throw ex;
            }
        }

        #region INotifyPropertyChanged Members

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged(string propertyName) {
            if (this.PropertyChanged != null) {
                this.PropertyChanged(this, new PropertyChangedEventArgs(propertyName));
            }
        }

        #endregion
        

        #region ICleanup Members

        public void Cleanup() {
            try {
                if (_client != null) {
                  //  _client.Close();
                   // _client = null;
                }
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
            }
        }

        #endregion
    }
}
