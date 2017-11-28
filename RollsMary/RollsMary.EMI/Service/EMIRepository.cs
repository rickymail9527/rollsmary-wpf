using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Global;
using RollsMary.EMI.EMIService;
using System.ServiceModel;

namespace RollsMary.EMI.Service {
    public class EMIRepository : IEMIRepository {
        private EMIServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            EMIServiceClient _client = new EMIServiceClient(_certBaseBinding, ConnectionSet.EMIEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<EMIService.IEMIService>.Configure(_client);
            return _client;
        }
        public async Task<GetUsrCapitalTranRp> GetUsrCapitalTranAsync(GetUsrCapitalTranRt pRt) {
            GetUsrCapitalTranRp _rtn = new GetUsrCapitalTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrCapitalTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_Store_RefNoRp> GetCapitalTran_Store_RefNoAsync(GetCapitalTran_Store_RefNoRt pRt) {
            GetCapitalTran_Store_RefNoRp _rtn = new GetCapitalTran_Store_RefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTran_Store_RefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrCapitalTran_Store_RefNoRp> GetUsrCapitalTran_Store_RefNoAsync(GetUsrCapitalTran_Store_RefNoRt pRt) {
            GetUsrCapitalTran_Store_RefNoRp _rtn = new GetUsrCapitalTran_Store_RefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrCapitalTran_Store_RefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUsrCapitalRp> SetUsrCapitalAsync(SetUsrCapitalRt pRt) {
            SetUsrCapitalRp _rtn = new SetUsrCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrCapitalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUsrCapitalRp SetUsrCapital(SetUsrCapitalRt pRt) {
            SetUsrCapitalRp _rtn = new SetUsrCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUsrCapital(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrChipTranRp> GetUsrChipTranAsync(GetUsrChipTranRt pGetUsrChipTranRt) {
            GetUsrChipTranRp _rtn = new GetUsrChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrChipTranAsync(pGetUsrChipTranRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrChipTran_RefNoRp> GetUsrChipTran_RefNoAsync(GetUsrChipTran_RefNoRt pRt) {
            GetUsrChipTran_RefNoRp _rtn = new GetUsrChipTran_RefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrChipTran_RefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUsrChipTranWithdrawRp> SetUsrChipTranWithdrawAsync(SetUsrChipTranWithdrawRt pRt) {
            SetUsrChipTranWithdrawRp _rtn = new SetUsrChipTranWithdrawRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrChipTranWithdrawAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUsrChipTranWithdrawRp SetUsrChipTranWithdraw(SetUsrChipTranWithdrawRt pRt) {
            SetUsrChipTranWithdrawRp _rtn = new SetUsrChipTranWithdrawRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUsrChipTranWithdraw(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUsrChipTranEditRp SetUsrChipTranEdit(SetUsrChipTranEditRt pRt) {
            SetUsrChipTranEditRp _rtn = new SetUsrChipTranEditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUsrChipTranEdit(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrDepositWithdrawRequestRp> GetUsrDepositWithdrawRequestAsync(GetUsrDepositWithdrawRequestRt pRt) {
            GetUsrDepositWithdrawRequestRp _rtn = new GetUsrDepositWithdrawRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrDepositWithdrawRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUsrDepositWithdrawRequestRp> SetUsrDepositWithdrawRequestAsync(SetUsrDepositWithdrawRequestRt pRt) {
            SetUsrDepositWithdrawRequestRp _rtn = new SetUsrDepositWithdrawRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUsrDepositWithdrawRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrDepositWithdrawRequest_ByRowIDRp> GetUsrDepositWithdrawRequest_ByRowIDAsync(GetUsrDepositWithdrawRequest_ByRowIDRt pRt) {
            GetUsrDepositWithdrawRequest_ByRowIDRp _rtn = new GetUsrDepositWithdrawRequest_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrDepositWithdrawRequest_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrChipCapitalBalRp> GetUsrChipCapitalBalAsync(GetUsrChipCapitalBalRt pRt) {
            GetUsrChipCapitalBalRp _rtn = new GetUsrChipCapitalBalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrChipCapitalBalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
