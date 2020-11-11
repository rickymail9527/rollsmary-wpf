using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {

    [Export(typeof(IRoleModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class RoleModel : IRoleModel {

        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        /***
         * get all Roles
         * exec spq.spqRoleList '' ,'' ,'DEFAULT',0 ,0,''
         */
        public async Task<GetRoleLstRp> GetRoleLstRp(RoleListRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetRoleLstRp> _task = _client.GetRoleLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex);
                throw _ex;
            }
        }

        public async Task<NewRowRp> CreateUpdRolePrg(CreateRoleRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<NewRowRp> _task = _client.CreateUpdRolePrgAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex, rt);
                throw _ex;
            }
        }

        public async Task<CloneRoleRp> CloneRoleAndRoleProg(RoleRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<CloneRoleRp> _task = _client.CloneRoleAndPrgAsync(rt);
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

        public async Task<GetRoleProgRp> GetRoleProg(RoleProgRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetRoleProgRp> _task = _client.GetRoleProgAsync(rt);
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

        public async Task<OnlyMsgRp> DeleteRole(RoleProgRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<OnlyMsgRp> _task = _client.DeleteRoleAsync(rt);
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

        public async Task<GetMenuRp> GetMenu(GetMenuRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetMenuRp> _task = _client.GetMenuAsync(rt);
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
                   // _client.Close();
                    //_client = null;
                }
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
            }
        }

        #endregion
    }
}
