using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.EMI.EMIService;

namespace RollsMary.EMI.Service {
    public interface IEMIRepository {

        Task<GetUsrCapitalTranRp> GetUsrCapitalTranAsync(GetUsrCapitalTranRt pRt);
        Task<GetCapitalTran_Store_RefNoRp> GetCapitalTran_Store_RefNoAsync(GetCapitalTran_Store_RefNoRt pRt);
        Task<GetUsrCapitalTran_Store_RefNoRp> GetUsrCapitalTran_Store_RefNoAsync(GetUsrCapitalTran_Store_RefNoRt pRt);
        Task<SetUsrCapitalRp> SetUsrCapitalAsync(SetUsrCapitalRt pRt);
        SetUsrCapitalRp SetUsrCapital(SetUsrCapitalRt pRt);
        Task<GetUsrChipTranRp> GetUsrChipTranAsync(GetUsrChipTranRt pRt);
        Task<GetUsrChipTran_RefNoRp> GetUsrChipTran_RefNoAsync(GetUsrChipTran_RefNoRt pRt);
        Task<SetUsrChipTranWithdrawRp> SetUsrChipTranWithdrawAsync(SetUsrChipTranWithdrawRt pRt);
        SetUsrChipTranWithdrawRp SetUsrChipTranWithdraw(SetUsrChipTranWithdrawRt pRt);
        SetUsrChipTranEditRp SetUsrChipTranEdit(SetUsrChipTranEditRt pRt);
        Task<GetUsrDepositWithdrawRequestRp> GetUsrDepositWithdrawRequestAsync(GetUsrDepositWithdrawRequestRt pRt);
        Task<SetUsrDepositWithdrawRequestRp> SetUsrDepositWithdrawRequestAsync(SetUsrDepositWithdrawRequestRt pRt);
        Task<GetUsrDepositWithdrawRequest_ByRowIDRp> GetUsrDepositWithdrawRequest_ByRowIDAsync(GetUsrDepositWithdrawRequest_ByRowIDRt pRt);
        Task<GetUsrChipCapitalBalRp> GetUsrChipCapitalBalAsync(GetUsrChipCapitalBalRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

    }
}
