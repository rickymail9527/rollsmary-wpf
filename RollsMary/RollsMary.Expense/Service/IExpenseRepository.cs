using RollsMary.Expense.ExpenseService;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Expense.Service {
    public interface IExpenseRepository {
        Task<GetExpTranCardRp> GetExpTranCard(GetExpTranCardRt pRt);

        Task<GetExpTranCard_ByRowIDRp> GetExpTranCard_ByRowId(long RowID);

        Task<String> SetExpTranCard(List<GetExpTranCard_ByRowIDResult> pExpTranCardData, char pActionType);

        Task<GetCompCageListRp> GetCompCageLst(GetCompCageRt pRt);

        Task<GetAgentCardRp> GetAgentCard(string pAgentCodeIn);

        Task<GetAgentCardRp> GetAgentCard(GetAgentCardRt pRt);

        Task<GetAgentCard_ByRowIDRp> GetAgentCard_ByRowId(long RowID);

        Task<string> SetAgentCard(List<GetAgentCard_ByRowIDResult> pSetAgentCardData, char pActionType, bool pSetCredit = false);

        Task<GetAgentCardCreditTranRp> GetAgentCardCreditTran(GetAgentCardTranRt pRt);

        Task<GetAgentCardCreditTran_ByCardCodeInRp> GetAgentCardCreditTran_ByCardCodeIn(GetAgentCardTranRt pRt);

        Task<string> SetAgentCardCreditTran(List<GetAgentCardCreditTran_ByCardCodeInResult> pSetAgentCardData, char pActionType);

        Task<GetAgentCardCashTranRp> GetAgentCardCashTran(GetAgentCardTranRt pRt);

        Task<GetAgentCardCashTran_ByRowIDRp> GetAgentCardCashTran_ByRowId(long RowID);

        Task<string> SetAgentCardCashTran(List<GetAgentCardCashTran_ByRowIDResult> pSetAgentCardData, char pActionType);

        Task<GetBFTranRp> GetBFTran(GetBFTranRt pRt);

        Task<GetBFTran_ByRowIDRp> GetBFTran_ByRowId(long RowID);

        Task<GetBFTran_ByRowIDRp> GetBFTranByRowId(long RowID);

        Task<GetBFTranRtn_ByBFRIDRp> GetBFTranRtn_ByBFRID(long RowID);

        Task<string> SetBFTran(List<GetBFTran_ByRowIDResult> pSetBFTranData, char pActionType);

        Task<GetExpenseManagementRp> GetExpenseManagement(int pCompNo);

        Task<decimal?> GetExpDefault(GetExpDefaultRt pRt);

        Task<GenAccessTokenRp> GenAccessToken(string pRt);

        Task<GetExcelExportRp> GetExcelExport(string pToken);

        Task<GetBFTranOutStandingRp> GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode);

        Task<GetOutstandingBFExpListByAgent_ExpenseRp> GetOutstandingBFExpListByAgent_Expense(GetOutstandingBFExpListByAgent_ExpenseRt pRt);

        Task<GetAgentCardApplicationRp> GetAgentCardApplication(GetAgentCardApplicationRt pRt);

        Task<GetAgentCardApplication_ByRowIDRp> GetAgentCardApplication_ByRowId(long RowID);

        Task<string> SetAgentCardApplication(List<GetAgentCardApplication_ByRowIDResult> pSetAgentCardApplicationData, char pActionType, bool pSetCredit = false);

    }
}
