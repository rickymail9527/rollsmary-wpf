using RollsMary.VIP.VIPService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.VIP.Service {
    public interface IVipRepository {
        Task<GetTipsTranFilterRp> GetTipsTranFilter(GetTipsTranFilterRt pRt);

        Task<GetAgent_ByKeyRp> GetAgent_ByKeyAsync(GetAgent_ByKeyRt pRt);
        Task<GetUsr_ByRowIDRp> GetUsr_ByRowIDAsync(GetUsr_ByRowIDRt pRt);

        SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode = false);

        Task<GetVIPRollTranInTouchRp> GetVIPRollTranInTouchAsync(GetVIPRollTranInTouchRt pRt);

        SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt);

    }
}
