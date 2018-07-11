using System.ServiceModel;
using Newtonsoft.Json;
using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {
    [Export(typeof(ICustomerModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class CustomerModel : ICustomerModel {
        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
        public async Task<GetCustomerDtlRp> GetCustomerList(CustomerRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<GetCustomerDtlRp> _task = _client.GetCustomerListAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce, rt);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex, rt);
                throw _ex;
            }
        }

        public async Task<GetCustomerRp> GetCustomerByRowID(GetByRowIdRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetCustomerRp> _task = _client.GetCustomerByRowIdAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce, rt);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex, rt);
                throw _ex;
            }
        }

        public async Task<OnlyMsgRp> CreateUpdCustomer(CreateCustomerRt rt) {
            try {
                //throw new Exception("test exception");
                rt.wDelayTime = AcsShared.DelayTime;
                Task<OnlyMsgRp> _task = _client.CreateUpdCustomerAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException _ce) {
                AcsUtils.WriteEvtLog(_ce, rt);
                throw _ce;
            }
            catch (Exception _ex) {
                AcsUtils.WriteEvtLog(_ex, rt);
                throw _ex;
            }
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
                   // _client.Close();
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
