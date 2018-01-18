using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {

    [Export(typeof(ICompanyModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class CompanyModel : ICompanyModel {
        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public async Task<GetCompanyLstRp> GetCompanyLst(CompanyRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetCompanyLstRp> _task = _client.GetCompanyLstAsync(rt);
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