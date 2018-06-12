using RollsMary.IISMonitorModel.RollingService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;

namespace RollsMary.IISMonitorModel.Service {
    public class RollingRepository : IRollingRepository {
        private RollingServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            RollingServiceClient _client = new RollingServiceClient(_certBaseBinding, ConnectionSet.RollingEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IRollingService>(_client);
            return _client;
        }

        public SetCounterRollingRp SetCounterRolling(SetCounterRollingRt pRt) {
            SetCounterRollingRp _rtn = new SetCounterRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCounterRolling(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ERollTranRecordInsertXMLRp ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt) {
            ERollTranRecordInsertXMLRp _rtn = new ERollTranRecordInsertXMLRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ERollTranRecordInsertXML(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCounterBalV3Rp SetCounterBalV3(SetCounterBalV3Rt pRt) {
            SetCounterBalV3Rp _rtn = new SetCounterBalV3Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCounterBalV3(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCountbalDtlRp SetCounterBalDtl(SetCounterBalDtlRt pRt) {
            SetCountbalDtlRp _rtn = new SetCountbalDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCounterBalDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetBaseRp SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCounterBalAuditV2(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCounterRollingCheckOutRp SetCounterRollingCheckOut(SetCounterRollingCheckOutRt pRt) {
            SetCounterRollingCheckOutRp _rtn = new SetCounterRollingCheckOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCounterRollingCheckOut(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
