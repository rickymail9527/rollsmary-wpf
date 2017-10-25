using RollsMary.Share.Global;
using RollsMary.SMS.SMSOperateDbService;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.SMS.Service {
    public class SMSOperateDbRepository : ISMSOperateDbRepository {
        private SMSOperateDbServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            SMSOperateDbServiceClient _client = new SMSOperateDbServiceClient(_certBaseBinding,
                ConnectionSet.SMSOperateDbEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<SMSOperateDbService.ISMSOperateDbService>.Configure(_client);
            return _client;
        }

        public SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt, bool pIsResend = false, bool pIsSMSPreview = false) {
            SetTransferSMSRp _rtn = new SetTransferSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferSMS(pRt, pIsResend, pIsSMSPreview);
                } catch (Exception e) {  
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<SetTransferSMSRp> SetTransferSMSAsync(SetTransferSMSRt pRt, bool pIsResend = false, bool pIsSMSPreview = false) {
            SetTransferSMSRp _rtn = new SetTransferSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTransferSMSAsync(pRt, pIsResend, pIsSMSPreview);
                } catch (Exception e) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<string> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
