using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.ComponentModel.Composition;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models.Models {

    [Export(typeof(IOperateModel))]
    [PartCreationPolicy(CreationPolicy.Shared)]
    public class OperateModel : IOperateModel {
        private RollexServiceClient _client = new RollexServiceClient();
        private NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();

        public async Task<GetOperateTranDtlLstRp> GetOperateTranLst(GetOperateTranDtlRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<GetOperateTranDtlLstRp> _task = _client.GetOperateTranDtlLstAsync(rt);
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

        public async Task<GetOperateTranRp> GetOperateTranDtl(long pRowID) {
            GetOperateTranDtlRt _rt = new GetOperateTranDtlRt() { pRowID = pRowID };
            try {
                _rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateTranRp> _task = _client.GetOperateTranDtlAsync(_rt);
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

        public async Task<GetOperateCompDtlRp> GetOperateCompDtl(OperateCompRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateCompDtlRp> _task = _client.GetOperateCompDtlAsync(rt);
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

        public async Task<GetOperateCompRp> GetOperateComp(OperateCompRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateCompRp> _task = _client.GetOperateCompAsync(rt);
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

        public async Task<NewRowRp> CreateUpdOperateComp(CreateOperateCompRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<NewRowRp> _task = _client.CreateUpdOperateCompAsync(rt);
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

        public async Task<NewRowRp> CreateUpdOpCompDtl(CreateOperateCompDtlRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<NewRowRp> _task = _client.CreateUpdOperateCompDtlAsync(rt);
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

        public async Task<GetOperateSMSLstRp> GetOperateSMSLst(GetOperateSMSRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<GetOperateSMSLstRp> _task = _client.GetOperateSMSLstAsync(rt);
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

        public async Task<GetOperateCompCreditLstRp> GetOperateCompCreditList(OperateCompCreditRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<GetOperateCompCreditLstRp> _task = _client.GetOperateCompCreditListAsync(rt);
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

        public async Task<NewRowRp> CreateOperateCompCredit(CreateOperateCompCreditRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<NewRowRp> _task = _client.CreateOperateCompCreditAsync(rt);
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

        public async Task<GetOperateCompCreditRp> GetOperateCompCreditByRowID(GetOperateCompCreditRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateCompCreditRp> _task = _client.GetOperateCompCreditByRowIDAsync(rt);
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

        public async Task<CheckOperateStatusBeforeSettleRp> CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<CheckOperateStatusBeforeSettleRp> _task = _client.CheckOperateStatusBeforeSettleAsync(rt);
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

        public async Task<ActionGameSettleRp> ActionGameSettle(ActionGameSettleRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeLong;
                Task<ActionGameSettleRp> _task = _client.ActionGameSettleAsync(rt);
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

        public async Task<GetOperateCompByFiltersRp> GetOperateCompLstByFilters(GetOperateCompByFiltersRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateCompByFiltersRp> _task = _client.GetOperateCompLstByFiltersAsync(rt);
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

        public async Task<ActionOperateRp> ActionOperate(ActionOperateRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeMax;
                Task<ActionOperateRp> _task = _client.ActionOperateAsync(rt);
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

        public async Task<ActionOperateTranDtlPhotoRp> ActionOperateTranDtlPhotoInsert(ActionOperateTranDtlPhotoRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<ActionOperateTranDtlPhotoRp> _task = _client.ActionOperateTranDtlPhotoInsertAsync(rt);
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

        public async Task<GetOperateTranCompLstRp> GetOperateTranCompLst(GetOperateTranCompRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateTranCompLstRp> _task = _client.GetOperateTranCompLstAsync(rt);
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

        public async Task<GetOperateTranDtlLstRp> GetOperateTranDtlLst(GetOperateTranDtlRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTimeMax;
                Task<GetOperateTranDtlLstRp> _task = _client.GetOperateTranDtlLstAsync(rt);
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

        public async Task<GetOperateGameSiteLstRp> GetOperateGameSiteLst() {
            try {
                Task<GetOperateGameSiteLstRp> _task = _client.GetOperateGameSiteLstAsync();
                if (_task == await Task.WhenAny(_task, Task.Delay(AcsShared.DelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
                throw ex;
            }
        }

        public async Task<GetCurrencyLstRp> GetCurrencyLst(GetCurrencyLstRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetCurrencyLstRp> _task = _client.GetCurrencyLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
                throw ex;
            }
        }

        public async Task<GetOperateTranSettleLstRp> GetOperateTranSettleLst(GetOperateTranSettleRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateTranSettleLstRp> _task = _client.GetOperateTranSettleLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
                throw ex;
            }
        }

        public async Task<GetOperateTranDtlPhotoRp> GetOperateTranSettleLst(GetOperateTranDtlPhotoRt rt) {
            try {
                rt.wDelayTime = AcsShared.DelayTime;
                Task<GetOperateTranDtlPhotoRp> _task = _client.GetOperateTranDtlPhotoLstAsync(rt);
                if (_task == await Task.WhenAny(_task, Task.Delay(rt.wDelayTime))) {
                    return await _task;
                }
                else {
                    throw new CustomException(SysMsg.err_TIMEOUT.ToString());
                }
            }
            catch (CustomException ce) {
                AcsUtils.WriteEvtLog(ce);
                throw ce;
            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex);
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