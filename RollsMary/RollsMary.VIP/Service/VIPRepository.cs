using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.VIP.VIPService;
using System;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public class VIPRepository : IVIPRepository {
        #region Service Client
        private VIPServiceClient CreateClient() {
            var _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            var _client = new VIPServiceClient(_certBaseBinding, ConnectionSet.VIPEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IVIPService>(_client);
            return _client;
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
        #endregion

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
        #endregion

        #region 文檔
        public GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt) {
            return this.Invoke(_client => _client.GetDocumentForVIP(pRt));
        }
        #endregion

        #region 報表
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
        #endregion
    }
}
