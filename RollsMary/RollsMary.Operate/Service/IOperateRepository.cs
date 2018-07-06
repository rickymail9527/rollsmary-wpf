using RollsMary.Base.BaseService;
using RollsMary.Operate.OperateService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Operate.Service {
    public interface IOperateRepository {
        Task<GetOperateCompLstRp> GetOperateCompLst(GetOperateCompLstRt pRt);
        Task<GetOperateCompDtlRp> GetOperateCompDtl(GetOperateCompDtlRt pRt);
        Task<SetOperateCompRp> SetOperateComp(SetOperateCompRt pRt);

        Task<OnlyMsgRp> SetOperateCompDtl(SetOperateCompDtlRt pRt);

        Task<OnlyMsgRp> SetOperateCompCredit(SetOperateCompCreditRt pRt);
        Task<GetOperateCompCreditRp> GetOperateCompCredit(GetOperateCompCreditRt pRt);

        Task<GetOperateSMSRp> GetOperateSMS(GetOperateSMSRt pRt);

        Task<OnlyMsgRp> SetOperateTranSMS(SetOperateTranSMSRt pRt);

        Task<OnlyMsgRp> GenOperateDailySMS(GenOperateDailySMSRt pRt);

        Task<OnlyMsgRp> SetProcessSMS(RollsMary.Share.Models.SMS.SetProcessSMSModel pRt);

        #region  營運Db Join Rollsmary table相關的Function 
        Task<GetOpUsr_ByKeyListRp> GetOpUsr_ByKeyList(GetOp_ByKeyListRt pRt);
        Task<GetOpUsr_ByStrKeyListRp> GetOpUsr_ByStrKeyList(GetOpUsr_ByStrKeyListRt pRt);
        Task<GetOpCurrRate_ByCurrCodeListRp> GetOpCurrRate_ByCurrCodeList(GetOp_ByCodeKeyListRt pRt);
        Task<GetOpValue_OperateCompDtl_ByKeyListRp> GetOpValue_OperateCompDtl_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);
        Task<GetOpValue_OperateTranDtl_ByKeyListRp> GetOpValue_OperateTranDtl_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);
        //Task<GetOpValue_OperateTranInOrUp_ByKeyListRp> GetOpValue_OperateTranInOrUp_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);
        //Task<GetOpValue_EOperateSettleProcess_ByKeyListRp> GetOpValue_EOperateSettleProcess_ByKeyList(GetOp_ByTableCodeKeyListRt pRt);
        #endregion  營運Db Join Rollsmary table相關的Function 

        Task<GetOperateGameSiteLstRp> GetOperateGameSiteLst();

        Task<GetRollTranDtlByOperateTranDtlRIDRp> GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt);

        CheckOperateSettleCutOffRp CheckOperateSettleCutOff(CheckOperateSettleCutOffRt pRt);

        //Task<OnlyMsgRp> SetOpExt_EOperateTranInsertUpdate(SetOpExt_EOperateTranInsertUpdateRt pRt);

        //Task<OnlyMsgRp> SetOpExt_EOperateSettleProcess(SetOpExt_EOperateSettleProcessRt pRt);
    }
}
