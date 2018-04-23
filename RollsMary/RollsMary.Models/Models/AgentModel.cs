using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {
    [Export(typeof(IAgentModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class AgentModel : IAgentModel {
        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public async Task<GetAgentLstRp> GetAgentLst(AgentRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<GetAgentLstRp> _task = _client.GetAgentLstAsync(rt);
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

        public async Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetAgentByAgentCodeRp> _task = _client.GetAgentByAgentCodeAsync(rt);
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

        public async Task<GetLevelSetRp> GetLevelSet(OnlyBaseRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetLevelSetRp> _task = _client.GetLevelSetAsync(rt);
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

        public async Task<GetCountryLstRp> GetCountryLst(OnlyBaseRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetCountryLstRp> _task = _client.GetCountryLstAsync(rt);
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

        public async Task<GetAgentLangLstRp> GetAgentLangLst(OnlyBaseRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetAgentLangLstRp> _task = _client.GetAgentLangLstAsync(rt);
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

        public async Task<CreateAgentRp> CreateAgent(CreateAgentRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<CreateAgentRp> _task = _client.CreateAgentAsync(rt);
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

        public async Task<OnlyMsgRp> UpdateAgent(CreateAgentRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<OnlyMsgRp> _task = _client.UpdateAgentAsync(rt);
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

        public async Task<OnlyMsgRp> DeleteAgent(CreateAgentRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<OnlyMsgRp> _task = _client.DeleteAgentAsync(rt);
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

        public async Task<GetAgentExistsRp> GetAgentExists(GetAgentExistsRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetAgentExistsRp> _task = _client.GetAgentExistsAsync(rt);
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

        public async Task<GetMAgentSameCodeRp> GetMAgentSameCode(GetMAgentSameCodeRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetMAgentSameCodeRp> _task = _client.GetMAgentSameCodeAsync(rt);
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

        public async Task<GetAgentAnyTranRp> GetAgentAnyTran(GetAgentAnyTranRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetAgentAnyTranRp> _task = _client.GetAgentAnyTranAsync(rt);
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

        public async Task<GetAgentRemarkHisRp> GetAgentRemarkHis(GetAgentRemarkHisRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetAgentRemarkHisRp> _task = _client.GetAgentRemarkHisAsync(rt);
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

        public async Task<GetMAgentRp> GetMAgent(GetMAgentRt rt) 
        {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetMAgentRp> _task = _client.GetMAgentAsync(rt);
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

        public async Task<GetMAgentRp> GetMAgentByCodeIn(GetMAgentByCodeInRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetMAgentRp> _task = _client.GetMAgentByCodeInAsync(rt);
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

        public async Task<OnlyMsgRp> CreateUpdAgentRemarkHis(CreateUpdAgentRemarkHisRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<OnlyMsgRp> _task = _client.CreateUpdAgentRemarkHisAsync(rt);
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

        public async Task<GetOperateAgentCustomerRp> GetOperateAgentCustomerLst(GetOperateAgentCustomerRt rt) {
            try {
                Task<GetOperateAgentCustomerRp> _task = _client.GetOperateAgentCustomerLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(AcsShared.DelayTime))) {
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
                  //  _client = null;
                }
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
            }
        }

        #endregion
    }
}