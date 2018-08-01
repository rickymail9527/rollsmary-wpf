using RollsMary.VIP.VIPService;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public interface IVipRepository {
        Task<GetTipsTranFilterRp> GetTipsTranFilter(GetTipsTranFilterRt pRt);

        Task<GetAgent_ByKeyRp> GetAgent_ByKeyAsync(GetAgent_ByKeyRt pRt);
        Task<GetUsr_ByRowIDRp> GetUsr_ByRowIDAsync(GetUsr_ByRowIDRt pRt);

        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false);

        Task<GetVIPServiceListRp> GetVIPServiceListAsync(GetVIPServiceListRt pRt);

        Task<GetVIPServiceStaffListRp> GetVIPServiceStaffListAsync(GetVIPServiceStaffListRt pRt);

        Task<GetVIPRollTranInTouchRp> GetVIPRollTranInTouchAsync(GetVIPRollTranInTouchRt pRt);

        SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt);

        Task<GetVIPRollTranRp> GetVIPRollTranAsync(GetVIPRollTranRt pRt);

        Task<GetVIPServiceDtlRp> GetVIPServiceDtlAsync(GetVIPServiceDtlRt pRt);

        Task<GetVIPServiceDtlByLstFilterRp> GetVIPServiceDtlByLstFilterAsync(GetVIPServiceListRt pRt);

        Task<GetVIPServiceRp> GetVIPServiceAsync(GetVIPServiceRt pRt);

        Task<SUNVIP_SetVIPServiceRecordRp> SUNVIP_SetVIPServiceRecordAsync(SUNVIP_SetVIPServiceRecordRt pRt);

        Task<GetVIPInTouchAgentIdentityRp> GetVIPInTouchAgentIdentityAsync(GetVIPInTouchAgentIdentityRt pRt);

        Task<GetVIPServiceStaffRp> GetVIPServiceStaffAsync(GetVIPServiceStaffRt pRt);

        Task<GetRollTranInTouchLstRp> GetRollTranInTouchLstAsync(GetRollTranInTouchLstRt pRt);

        Task<GetRollTranInTouchLst_HistoryRp> GetRollTranInTouchLst_HistoryAsync(GetRollTranInTouchLst_HistoryRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

    }
}
