using RollsMary.Base.IVRService;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.Base.Service {

    public class IVRRepository : IIVRRepository {

        private IVRServiceClient CreateClient() {

            /*
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            IVRServiceClient _client = new IVRServiceClient(_certBaseBinding, ConnectionSet.IVREndpointAddress);
            Acs.Gz.ServiceModel.Proxy<IVRService.IIVRService>.Configure(_client);
            return _client;
           */

            /*2018-06-28 上面這個Post List時會報Error: 
            (WebException:  Cannot process the message because the content type 'multipart/related;start-info="application/soap+xml"' 
            was not the expected type 'application/soap+msbin1+gzip'..)
            所以改為以下方式*/
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            IVRServiceClient _client = new IVRServiceClient(_certBaseBinding, ConnectionSet.IVREndpointAddress);
            Share.Utils.ConfigureCustomBinding<IIVRService>(_client);
            return _client;
        }

        public SetCiscoAPIRp SetAPIClickToDial(SetAPIClickToDialRt pRt) {
            SetCiscoAPIRp _rtn = new SetCiscoAPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAPIClickToDial(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetCiscoAPIRp SetAPIRedial(SetAPIRedialRt pRt) {
            SetCiscoAPIRp _rtn = new SetCiscoAPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAPIRedial(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetCiscoAPIRp SetAPIOtp(SetAPIOtpRt pRt) {
            SetCiscoAPIRp _rtn = new SetCiscoAPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAPIOtp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetCiscoAPIRp SetAPIPinVerify(SetAPIPinVerifyRt pRt) {
            SetCiscoAPIRp _rtn = new SetCiscoAPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAPIPinVerify(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetCiscoAPIRp SetAPIPinReset(SetAPIPinResetRt pRt) {
            SetCiscoAPIRp _rtn = new SetCiscoAPIRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAPIPinReset(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetPasswordByTokenRp GetPasswordByToken(GetPasswordByTokenRt pGetPasswordByTokenRt) {
            GetPasswordByTokenRp _rtn = new GetPasswordByTokenRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPasswordByToken(pGetPasswordByTokenRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public Setdb_ivr1_bufferRp Setdb_ivr1_buffer(Setdb_ivr1_bufferRt pSetdb_ivr1_bufferRt) {
            Setdb_ivr1_bufferRp _rtn = new Setdb_ivr1_bufferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.Setdb_ivr1_buffer(pSetdb_ivr1_bufferRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetPasswordByToken_QueueRp GetPasswordByToken_Queue(GetPasswordByToken_QueueRt pGetPasswordByToken_QueueRt) {
            GetPasswordByToken_QueueRp _rtn = new GetPasswordByToken_QueueRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPasswordByToken_Queue(pGetPasswordByToken_QueueRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetQueueMessageByTokenRp> GetQueueMessageByTokenAsync(GetQueueMessageByTokenRt pGetQueueMessageByTokenRt) {
            GetQueueMessageByTokenRp _rtn = new GetQueueMessageByTokenRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetQueueMessageByTokenAsync(pGetQueueMessageByTokenRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public Setdb_ivr_queueRp Setdb_ivr_queue(Setdb_ivr_queueRt pSetdb_ivr_queueRt) {
            Setdb_ivr_queueRp _rtn = new Setdb_ivr_queueRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.Setdb_ivr_queue(pSetdb_ivr_queueRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAppsLatestStatusRp GetAppsLatestStatus(GetAppsLatestStatusRt pGetAppsLatestStatusRt) {
            GetAppsLatestStatusRp _rtn = new GetAppsLatestStatusRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAppsLatestStatus(pGetAppsLatestStatusRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<SetApiAuthDoneRp> SetApiAuthDoneAsync(SetApiAuthDoneRt pRt) {
            SetApiAuthDoneRp _rtn = new SetApiAuthDoneRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetApiAuthDoneAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public PostAgentPasswordActionRp PostAgentPasswordAction(PostAgentPasswordActionRt pPostAgentPasswordActionRt) {
            PostAgentPasswordActionRp _rtn = new PostAgentPasswordActionRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.PostAgentPasswordAction(pPostAgentPasswordActionRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetIVRActionVerifyRequestDtlRp> GetIVRActionVerifyRequestDtlAsync(GetIVRActionVerifyRequestDtlRt pRt) {
            GetIVRActionVerifyRequestDtlRp _rtn = new GetIVRActionVerifyRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIVRActionVerifyRequestDtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessIVRActionVerifyRequestRp> SetProcessIVRActionVerifyRequestAsync(SetProcessIVRActionVerifyRequestRt pRt) {
            SetProcessIVRActionVerifyRequestRp _rtn = new SetProcessIVRActionVerifyRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessIVRActionVerifyRequestAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetIVRActionVerifyRequestByRowIDRp> GetIVRActionVerifyRequestByRowIDAsync(GetByRowIdRt_IVR pRt) {
            GetIVRActionVerifyRequestByRowIDRp _rtn = new GetIVRActionVerifyRequestByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIVRActionVerifyRequestByRowIDAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<SetIVRActionVerifyRequestRp> SetIVRActionVerifyRequestAsync(SetIVRActionVerifyRequestRt pRt) {
            SetIVRActionVerifyRequestRp _rtn = new SetIVRActionVerifyRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIVRActionVerifyRequestAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetApiLookUpRp> GetApiLookUp(GetApiLookUpRt pRt) {
            GetApiLookUpRp _rtn = new GetApiLookUpRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetApiLookUpAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetUsrSMSTel_ByTelRp GetUsrSMSTel_ByTel(GetUsrSMSTel_ByTelRt pRt) {
            GetUsrSMSTel_ByTelRp _rtn = new GetUsrSMSTel_ByTelRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsrSMSTel_ByTel(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
    }
}