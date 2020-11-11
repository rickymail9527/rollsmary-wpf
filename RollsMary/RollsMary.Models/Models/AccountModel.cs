using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {

    [Export(typeof(IAccountModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class AccountModel : IAccountModel {
        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public async Task<LoginRp> UserLoginAsync(UserLoginRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<LoginRp> _task = _client.UserLoginAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                    //LoginRp _rp = await _task;
                    //if (_rp.msg == SysMsg.OK.ToString()) {
                    //    return _rp;
                    //}
                    //else { throw new CustomException(_rp.msg); }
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

        public void Logout() {
            throw new NotImplementedException();
        }

        #region INotifyPropertyChanged Interface implementation

        public event PropertyChangedEventHandler PropertyChanged;

        protected virtual void OnPropertyChanged(string propertyName) {
            if (this.PropertyChanged != null) {
                this.PropertyChanged(this, new PropertyChangedEventArgs(propertyName));
            }
        }

        #endregion INotifyPropertyChanged Interface implementation


        #region ICleanup Members

        public void Cleanup() {
            try {
                if (_client != null) {
                    //_client.Close();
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