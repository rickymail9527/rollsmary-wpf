using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.VIP.VIPService;
using System;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public class VIPRepository : IVIPRepository {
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

        public SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false, char InsertUpdate_Mode = 'I') {
            SetTipsTranRp _rtn = new SetTipsTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTipsTran(pRt, pDepositMode, InsertUpdate_Mode);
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
                    _rtn = _client.SetVIPRollTranInTouch(pRt);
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

        public async Task<GetVIPServiceDtlRp> GetVIPServiceDtlAsync(GetVIPServiceDtlRt pRt) {
            GetVIPServiceDtlRp _rtn = new GetVIPServiceDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetVIPServiceDtlByLstFilterRp> GetVIPServiceDtlByLstFilterAsync(GetVIPServiceListRt pRt) {
            GetVIPServiceDtlByLstFilterRp _rtn = new GetVIPServiceDtlByLstFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceDtlByLstFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetVIPServiceRp> GetVIPServiceAsync(GetVIPServiceRt pRt) {
            GetVIPServiceRp _rtn = new GetVIPServiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SUNVIP_SetVIPServiceRecordRp> SUNVIP_SetVIPServiceRecordAsync(SUNVIP_SetVIPServiceRecordRt pRt) {
            SUNVIP_SetVIPServiceRecordRp _rtn = new SUNVIP_SetVIPServiceRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SUNVIP_SetVIPServiceRecordAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPInTouchAgentIdentityRp> GetVIPInTouchAgentIdentityAsync(GetVIPInTouchAgentIdentityRt pRt) {
            GetVIPInTouchAgentIdentityRp _rtn = new GetVIPInTouchAgentIdentityRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPInTouchAgentIdentityAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetVIPServiceStaffRp> GetVIPServiceStaffAsync(GetVIPServiceStaffRt pRt) {
            GetVIPServiceStaffRp _rtn = new GetVIPServiceStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceStaffAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranInTouchLstRp> GetRollTranInTouchLstAsync(GetRollTranInTouchLstRt pRt) {
            GetRollTranInTouchLstRp _rtn = new GetRollTranInTouchLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranInTouchLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRollTranInTouchLst_HistoryRp> GetRollTranInTouchLst_HistoryAsync(GetRollTranInTouchLst_HistoryRt pRt) {
            GetRollTranInTouchLst_HistoryRp _rtn = new GetRollTranInTouchLst_HistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRollTranInTouchLst_HistoryAsync(pRt);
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
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp, bMainCompNo = LoginInfo.wCompMainNo };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        private TResult Invoke<TResult>(Func<IVIPService, TResult> pMethod) {
            try {
                using (var _client = CreateClient()) {
                    return pMethod.Invoke(_client);
                }
            } catch (Exception e) {
                throw e;
            }
        }


        #region VIP客戶
        public ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt) {
            return this.Invoke(_client => _client.ActionVIPPerson(pRt));
        }

        public GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt) {
            return this.Invoke(_client => _client.GetVIPPersonLst(pRt));
        }

        public GetVIPPersonLstByAgentCodeRp GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt) {
            return this.Invoke(_client => _client.GetVIPPersonLstByAgentCode(pRt));
        }

        public GetVIPPersonShipLstRp GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt) {
            return this.Invoke(_client => _client.GetVIPPersonShipLst(pRt));
        }

        public GetAgentAuthLstForVIPRp GetAgentAuthLst(GetAgentAuthLstForVIPRt pRt) {
            return this.Invoke(_client => _client.GetAgentAuthLstForVIP(pRt));
        }

        public SetVIPPersonBirthdayRp SetVIPPersonBirthday(SetVIPPersonBirthdayRt pRt) {
            return this.Invoke(_client => _client.SetVIPPersonBirthday(pRt));
        }
        #endregion

        #region VIP客戶生日
        public ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt) {
            return this.Invoke(_client => _client.ActionBirthday(pRt));
        }

        public GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayLst(pRt));
        }

        public GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayGiftLst(pRt));
        }

        public GetAgentFollowForVIPRp GetAgentFollow(GetAgentFollowForVIPRt pRt) {
            return this.Invoke(_client => _client.GetAgentFollowForVIP(pRt));
        }

        public GetBirthdayDailySummaryRp GetBirthdayDailySummary(GetBirthdayDailySummaryRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayDailySummary(pRt));
        }

        public GetBirthdayMonthSummaryRp GetBirthdayMonthSummary(GetBirthdayMonthSummaryRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayMonthSummary(pRt));
        }

        public GetBirthdayDailyLstRp GetBirthdayDailyLst(GetBirthdayDailyLstRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayDailyLst(pRt));
        }

        public GetBirthdayReportRp GetBirthdayReport(GetBirthdayReportRt pRt) {
            return this.Invoke(_client => _client.GetBirthdayReport(pRt));
        }
        #endregion

        #region 文檔
        public GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt) {
            return this.Invoke(_client => _client.GetDocumentForVIP(pRt));
        }
        #endregion

        public async Task<GetVIPRealTimeWorkRecordListRp> GetVIPRealTimeWorkRecordListAsync(GetVIPRealTimeWorkRecordListRt pRt) {
            GetVIPRealTimeWorkRecordListRp _rtn = new GetVIPRealTimeWorkRecordListRp();
            try {
                using (var _client = CreateClient()) {


                    _rtn = await _client.GetVIPRealTimeWorkRecordListAsync(pRt);
                }
            } catch (Exception ex) {
                throw ex;
            }

            return _rtn;
        }

        public async Task<GetVIPServiceAgentListRp> GetVIPServiceAgentListAsync(GetVIPServiceStaffListRt pRt) {
            GetVIPServiceAgentListRp _rtn = new GetVIPServiceAgentListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVIPServiceAgentListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SUNVIP_SetVIPRealTimeWorkRecordRp> SUNVIP_SetVIPRealTimeWorkRecordAsync(SUNVIP_SetVIPRealTimeWorkRecordRt pRt) {
            SUNVIP_SetVIPRealTimeWorkRecordRp _rtn = new SUNVIP_SetVIPRealTimeWorkRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SUNVIP_SetVIPRealTimeWorkRecordAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
