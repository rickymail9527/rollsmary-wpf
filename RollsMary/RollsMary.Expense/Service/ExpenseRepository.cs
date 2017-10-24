using RollsMary.Expense.ExpenseService;
using RollsMary.Share.Global;
using System;
using System.Collections.Generic;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Expense.Service {
    public class ExpenseRepository : IExpenseRepository {

        private ExpenseServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            ExpenseServiceClient _client = new ExpenseServiceClient(_certBaseBinding, ConnectionSet.ExpenseEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<ExpenseService.IExpenseService>.Configure(_client);
            return _client;
        }

        public async Task<GetExpTranCardRp> GetExpTranCard(GetExpTranCardRt pRt) {
            GetExpTranCardRp _rtn = new GetExpTranCardRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetExpTranCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExpTranCard_ByRowIDRp> GetExpTranCard_ByRowId(long RowID) {
            GetExpTranCard_ByRowIDRp _rtn = new GetExpTranCard_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpTranCard_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<String> SetExpTranCard(List<GetExpTranCard_ByRowIDResult> pExpTranData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetExpTranCardAsync(
                        new SetExpTranCardRt() {
                            pExpTranData = pExpTranData.ToArray(),
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCompCageListRp> GetCompCageLst(GetCompCageRt pRt) {
            GetCompCageListRp _rtn = new GetCompCageListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCompCageLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCardRp> GetAgentCard(string pAgentCodeIn) {
            GetAgentCardRp _rtn = new GetAgentCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardAsync(new GetAgentCardRt() { pAgentCodeIn = pAgentCodeIn, pStatus = "A", bMainCompNo = LoginInfo.wCompMainNo, bPageSize = Int32.MaxValue });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCardRp> GetAgentCard(GetAgentCardRt pRt) {
            GetAgentCardRp _rtn = new GetAgentCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCard_ByRowIDRp> GetAgentCard_ByRowId(long RowID) {
            GetAgentCard_ByRowIDRp _rtn = new GetAgentCard_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCard_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> SetAgentCard(List<GetAgentCard_ByRowIDResult> pAgentCardData, char pActionType, bool pSetCredit = false) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentCardAsync(new SetAgentCardRt() { pAgentCardData = pAgentCardData.ToArray(), pSetCredit = pSetCredit, bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCardCreditTranRp> GetAgentCardCreditTran(GetAgentCardTranRt pRt) {
            GetAgentCardCreditTranRp _rtn = new GetAgentCardCreditTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardCreditTranAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCardCreditTran_ByCardCodeInRp> GetAgentCardCreditTran_ByCardCodeIn(GetAgentCardTranRt pRt) {
            GetAgentCardCreditTran_ByCardCodeInRp _rtn = new GetAgentCardCreditTran_ByCardCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardCreditTran_ByCardCodeInAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> SetAgentCardCreditTran(List<GetAgentCardCreditTran_ByCardCodeInResult> pAgentCardData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentCardCreditTranAsync(new SetAgentCardCreditTranRt() { pAgentCardData = pAgentCardData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCardCashTranRp> GetAgentCardCashTran(GetAgentCardTranRt pRt) {
            GetAgentCardCashTranRp _rtn = new GetAgentCardCashTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardCashTranAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCardCashTran_ByRowIDRp> GetAgentCardCashTran_ByRowId(long RowID) {
            GetAgentCardCashTran_ByRowIDRp _rtn = new GetAgentCardCashTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardCashTran_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> SetAgentCardCashTran(List<GetAgentCardCashTran_ByRowIDResult> pAgentCardData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentCardCashTranAsync(new SetAgentCardCashTranRt() { pAgentCardData = pAgentCardData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBFTranRp> GetBFTran(GetBFTranRt pRt) {
            GetBFTranRp _rtn = new GetBFTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetBFTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTran_ByRowIDRp> GetBFTran_ByRowId(long RowID) {
            GetBFTran_ByRowIDRp _rtn = new GetBFTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTran_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTran_ByRowIDRp> GetBFTranByRowId(long RowID) {
            GetBFTran_ByRowIDRp _rtn = new GetBFTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBFTranRtn_ByBFRIDRp> GetBFTranRtn_ByBFRID(long RowID) {
            GetBFTranRtn_ByBFRIDRp _rtn = new GetBFTranRtn_ByBFRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranRtn_ByBFRIDAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetBFTran(List<GetBFTran_ByRowIDResult> pSetBFTranData, char pActionType) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBFTranAsync(new SetBFTranRt() { pBFTranData = pSetBFTranData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExpenseManagementRp> GetExpenseManagement(int pCompNo) {
            GetExpenseManagementRp _rtn = new GetExpenseManagementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetExpenseManagementAsync(new OnlyBaseRt() { bMainCompNo = pCompNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<decimal?> GetExpDefault(GetExpDefaultRt pRt) {
            decimal? _rtn = null;
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetExpDefaultAsync(pRt);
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

        public async Task<GetBFTranOutStandingRp> GetBFTranOutStanding(int pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pItemGrp, string pCurrCode) {
            GetBFTranOutStandingRp _rtn = new GetBFTranOutStandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBFTranOutStandingAsync(
                        new GetBFTranOutStandingRt() {
                            pCompNo = pCompNo,
                            pCageCodeIn = pCageCodeIn,
                            pYearMth = pYearMth,
                            pAgentCodeIn = pAgentCodeIn,
                            pItemGrp = pItemGrp,
                            pCurrCode = pCurrCode
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetOutstandingBFExpListByAgent_ExpenseRp> GetOutstandingBFExpListByAgent_Expense(GetOutstandingBFExpListByAgent_ExpenseRt pRt) {
            GetOutstandingBFExpListByAgent_ExpenseRp _rtn = new GetOutstandingBFExpListByAgent_ExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOutstandingBFExpListByAgent_ExpenseAsync(
                        new GetOutstandingBFExpListByAgent_ExpenseRt() {
                            pAgentCodeIn = pRt.pAgentCodeIn,
                            pYearMth = pRt.pYearMth
                        });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCardApplicationRp> GetAgentCardApplication(GetAgentCardApplicationRt pRt) {
            GetAgentCardApplicationRp _rtn = new GetAgentCardApplicationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardApplicationAsync(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCardApplication_ByRowIDRp> GetAgentCardApplication_ByRowId(long RowID) {
            GetAgentCardApplication_ByRowIDRp _rtn = new GetAgentCardApplication_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCardApplication_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> SetAgentCardApplication(List<GetAgentCardApplication_ByRowIDResult> pAgentCardApplicationData, char pActionType, bool pSetCredit = false) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentCardApplicationAsync(new SetAgentCardApplicationRt() { pAgentCardApplicationData = pAgentCardApplicationData.ToArray(), pSetCredit = pSetCredit, bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
    }
}
