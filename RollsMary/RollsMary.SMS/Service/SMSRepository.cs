using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.SMS.SMSService;
using System;
using System.Threading.Tasks;

namespace RollsMary.SMS.Service {

    public class SMSRepository : ISMSRepository {

        private SMSServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            SMSServiceClient _client = new SMSServiceClient(_certBaseBinding, ConnectionSet.SMSEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ISMSService>(_client);
            return _client;
        }

        public GetDataTableRp GetLastRowDataWithName(string pName) {
            GetDataTableRp _rtn = new GetDataTableRp();
            using (var _client = CreateClient()) {
                try {
                    GetLastRowDataWithNameRt _rt = new GetLastRowDataWithNameRt() {
                        pName = pName
                    };
                    _rtn = _client.GetLastRowDataWithName(_rt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetDataTableRp GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID) {
            GetDataTableRp _rtn = new GetDataTableRp();
            using (var _client = CreateClient()) {
                try {
                    GetDataWithStoredProcedureRt _rt = new GetDataWithStoredProcedureRt() {
                        pName = pStoreProcedureName,
                        pRowID = pRowID
                    };
                    _rtn = _client.GetDataWithStoredProcedure(_rt);
                } catch (Exception) {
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

        public SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt) {
            SetTransferSMSRp _rtn = new SetTransferSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferSMS(pRt);
                } catch (Exception e) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetTransferSMSRp SetTransferSMSCRM(SetTransferSMSCRMRt pRt) {
            SetTransferSMSRp _rtn = new SetTransferSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferSMSCRM(pRt);
                } catch (Exception e) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetTransferSMSRp SetTransferSMSCentre(SetTransferSMSCentreRt pRt) {
            SetTransferSMSRp _rtn = new SetTransferSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferSMSCentre(pRt);
                } catch (Exception e) {
                    throw;
                }
            }
            return _rtn;
        }

        public void GetMonthlyInterest_MissingSMS(GetMonthlyInterest_MissingSMSRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    _client.GetMonthlyInterest_MissingSMS(pRt);
                } catch (Exception) {
                    throw;
                }
            }
        }

        public async Task<string> SetSMSRecovery(SetSMSRecoveryRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSMSRecoveryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetOneTimePassword(SetOneTimePWRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOneTimePasswordAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetManualPendingSMSListRp> GetManualPendingSMSListAsync(GetManualPendingSMSListRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.GetManualPendingSMSListAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<GetSMSQueProcsByRowIDRp> GetSMSQueProcsByRowIDAsync(GetSMSQueProcsByRowIDRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.GetSMSQueProcsByRowIDAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<SetSUNERPSMSQueProcsRp> SetSUNERPSMSQueProcsAsync(SetSUNERPSMSQueProcsRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetSUNERPSMSQueProcsAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }
    }
}