using RollsMary.Foreign.ForeignService;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Foreign.Service {
    public interface IForeignRepository {

        Task<GetForeignTourLstRp> GetForeignTourLst(GetForeignTourLstRt pRt);

        Task<GetForeignTourByRowIdRp> GetForeignTourByRowId(GetByRowIdRt pRt);

        Task<GetForeignTourDtlByRIDRp> GetForeignTourDtlByRID(GetByRowIdRt pRt);

        Task<GetForeignTourDtlByTourRIDRp> GetForeignTourDtlByTourRID(GetByRowIdRt pRt);

        Task<GetForeignGameSiteListRp> GetForeignGameSiteList();

        Task<GetForeignTourByRowIdRp> SetForeignTour(SetForeignTourRt pRt);

        Task<SetBaseRp> SetForeignTourDtl(SetForeignTourDtlRt pRt);


        Task<GetForeignGameSiteLstRp> GetForeignGameSiteLst(string pCurrCode, string pGameSiteCode, int pPageNum, int pPageSize);

        Task<GetForeignGameSite_ByRowIDRp> GetForeignGameSite_ByRowID(long? pRowId);

        Task<GetForeignGameSiteDtl_ByGameSiteRowIDRp> GetForeignGameSiteDtl_ByGameSiteRowID(long? pRowId);

        Task<GetForeignGameSiteDtl_ByRowIDRp> GetForeignGameSiteDtl_ByRowID(long? pRowId);

        Task<SetBaseRp> SetForeignGameSite(List<GetForeignGameSiteResult> pData, ActionType pActionType);

        Task<SetBaseRp> SetForeignGameSiteDtl(List<GetForeignGameSiteDtl_ByRowIDResult> pData, ActionType pActionType);

        Task<GetForeignTranDtlRp> GetForeignTranDtlAsync(GetForeignTranDtlRt pRt);

        Task<GetForeignTranAgentRp> GetForeignTranAgentAsync(GetForeignRt pRt);

        Task<GetForeignTranDtlInOutRp> GetForeignTranDtlInOutAsync(GetForeignRt pRt);

        Task<GetForeignSiteCommDrinkRp> GetForeignSiteCommDrinkAsync(GetForeignSiteCommDrinkRt pRt);

        Task<GetForeignTranSettleRp> GetForeignTranSettleAsync(GetForeignRt pRt);

        Task<SetForeignRp> SetForeign(SetForeignRt pRt);

        SetForeignSettleRp SetForeignSettle(SetForeignSettleRt pRt);

        Task<GetForeignTourByTourNoRp> GetForeignTourByTourNoAsync(GetForeignRt pRt);

        Task<GetIOU_ForeignRp> GetIOU_Foreign(int? pCompNo, string pAgentCodeIn, string pRollTranNo, DateTime? pStartDateTime, string pCurrCode, string pCurrCodeAvailable);

        Task<SetRollTranSMSStatusForeignRp> SetRollTranSMSStatusForeign(long? pRollTranRid);

        Task<GetForeignTranDtlRollRp> GetForeignTranDtlRollAsync(GetForeignTranDtlRollRt pRt);

        Task<SetForeignV2Rp> SetForeignV2(SetForeignV2Rt pRt);

        Task<GetForeignTranDtl_ByRowIDRp> GetForeignTranDtl_ByRowID(long? pRowId);

        Task<SetForeignSettleV2Rp> SetForeignSettleV2Async(SetForeignSettleV2Rt pRt);

        SetForeignSettleV2Rp SetForeignSettleV2(SetForeignSettleV2Rt pRt);

        Task<GetForeignTranDtlV2Rp> GetForeignTranDtlV2Async(GetForeignTranDtlRt pRt);

        Task<GetForeignTranDtl_ByRefNoRp> GetForeignTranDtl_ByRefNoAsync(GetForeignTranDtlRt pRt);

        Task<GetForeignTranSettleV2Rp> GetForeignTranSettleV2Async(GetForeignRt pRt);
    }
}
