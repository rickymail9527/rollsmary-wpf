using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.VIP.VIPService;
using System;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public class VipRepository : IVipRepository {
        private VIPServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            VIPServiceClient _client = new VIPServiceClient(_certBaseBinding, ConnectionSet.VIPEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IVIPService>(_client);
            return _client;
        }

        public async Task<GetTipsTranFilterRp> GetTipsTranFilter(GetTipsTranFilterRt pRt) {
            GetTipsTranFilterRp _rtn = new GetTipsTranFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTipsTranFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgent_ByKeyRp> GetAgent_ByKeyAsync(GetAgent_ByKeyRt pRt) {
            GetAgent_ByKeyRp _rtn = new GetAgent_ByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_ByKeyAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsr_ByRowIDRp> GetUsr_ByRowIDAsync(GetUsr_ByRowIDRt pRt) {
            GetUsr_ByRowIDRp _rtn = new GetUsr_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsr_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false) {
            SetTipsTranRp _rtn = new SetTipsTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTipsTran(pRt, pDepositMode);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPServiceListRp> GetVIPServiceListAsync(GetVIPServiceListRt pRt) {
            GetVIPServiceListRp _rtn = new GetVIPServiceListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPServiceStaffListRp> GetVIPServiceStaffListAsync(GetVIPServiceStaffListRt pRt) {
            GetVIPServiceStaffListRp _rtn = new GetVIPServiceStaffListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceStaffListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPRollTranInTouchRp> GetVIPRollTranInTouchAsync(GetVIPRollTranInTouchRt pRt) {
            GetVIPRollTranInTouchRp _rtn = new GetVIPRollTranInTouchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPRollTranInTouchAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt) {
            SetVIPRollTranInTouchRp _rtn = new SetVIPRollTranInTouchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn =  _client.SetVIPRollTranInTouch(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPRollTranRp> GetVIPRollTranAsync(GetVIPRollTranRt pRt) {
            GetVIPRollTranRp _rtn = new GetVIPRollTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPRollTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }




    }
}
