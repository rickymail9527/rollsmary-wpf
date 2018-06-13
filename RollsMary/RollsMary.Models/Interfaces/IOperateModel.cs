using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {

    public interface IOperateModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {

        Task<GetOperateTranDtlLstRp> GetOperateTranLst(GetOperateTranDtlRt rt);

        Task<GetOperateTranRp> GetOperateTranDtl(long pRowID);
        /// <summary>
        /// 獲取營運公司列表的股東列表
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        Task<GetOperateCompDtlRp> GetOperateCompDtl(OperateCompRt rt);

        /// <summary>
        /// 獲取營運公司管理的公司列表
        /// </summary>
        /// <param name="rt"></param>
        /// <returns></returns>
        Task<GetOperateCompRp> GetOperateComp(OperateCompRt rt);

        Task<NewRowRp> CreateUpdOperateComp(CreateOperateCompRt rt);
        Task<NewRowRp> CreateUpdOpCompDtl(CreateOperateCompDtlRt rt);

        Task<GetOperateSMSLstRp> GetOperateSMSLst(GetOperateSMSRt rt);

        Task<GetOperateCompCreditLstRp> GetOperateCompCreditList(OperateCompCreditRt rt);
        Task<NewRowRp> CreateOperateCompCredit(CreateOperateCompCreditRt rt);

        Task<GetOperateCompCreditRp> GetOperateCompCreditByRowID(GetOperateCompCreditRt rt);
        Task<CheckOperateStatusBeforeSettleRp> CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt rt);
        Task<ActionGameSettleRp> ActionGameSettle(ActionGameSettleRt rt);
        
        Task<ActionOperateRp> ActionOperate(ActionOperateRt rt);
        Task<ActionOperateTranDtlPhotoRp> ActionOperateTranDtlPhotoInsert(ActionOperateTranDtlPhotoRt rt);

        Task<GetOperateTranCompLstRp> GetOperateTranCompLst(GetOperateTranCompRt rt);

        Task<GetOperateTranDtlLstRp> GetOperateTranDtlLst(GetOperateTranDtlRt rt);

        Task<GetOperateGameSiteLstRp> GetOperateGameSiteLst();

        Task<GetCurrencyLstRp> GetCurrencyLst(GetCurrencyLstRt rt);

        Task<GetOperateTranSettleLstRp> GetOperateTranSettleLst(GetOperateTranSettleRt rt);

        Task<GetOperateTranDtlPhotoRp> GetOperateTranSettleLst(GetOperateTranDtlPhotoRt rt);

        Task<GetOperateCompByFiltersRp> GetOperateCompLstByFilters(GetOperateCompByFiltersRt rt);
    }
}