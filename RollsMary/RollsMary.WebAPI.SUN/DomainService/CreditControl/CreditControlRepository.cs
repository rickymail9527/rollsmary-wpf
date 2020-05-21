using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.CreditControl {
    public class CreditControlRepository : BaseRepository, ICreditControlRepository {
        private IAutoMapper _autoMapper;
        public CreditControlRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }
        public Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>> GetCreditControlAssetByAgentCodeIn(string pAgentCodeIn, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>>> logic =
                dc => {
                    var dbResult = dc.GetCreditControlAsset_ByAgentCodeIn(pAgentCodeIn, pPage, pPageSize).ToList();
                    var result = _autoMapper.Mapper.Map<List<GetCreditControlAsset_ByAgentCodeInResult>, List<GetCreditControlAssetByAgentCodeInItemRp>>(dbResult);
                    int total = 0;
                    if (result.Any()) {
                        total = dbResult[0].RecordCount ?? 0;
                    }
                    return new Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>>(total, result);

                };
            return RetrieveDataFromSUNERP(logic);
        }

        public List<GetCreditControlItemRp> GetCreditControl(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, List<GetCreditControlItemRp>> logic =
                dc => _autoMapper.Mapper.Map<IEnumerable<GetCreditControlResult>, IEnumerable<GetCreditControlItemRp>>(dc.GetCreditControl(pAgentCodeIn)).ToList();
            return RetrieveDataFromSUNERP(logic);
        }

        public SetCreditControlAssetRp SetCreditControlAsset(string pBaseJson, string pJson, int pMainCompNo) {

            Func<SUN_SUNERPDataContext, SetCreditControlAssetRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetCreditControlAssetRp rp = new SetCreditControlAssetRp();
                    var result = dc.SetCreditControlAsset(pBaseJson, pJson, pMainCompNo, 'Y', ref errCode, ref errMsg).ToList();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.RowIDList = result?.Select(r => r.RowID).ToList();
                    rp.RecordCount = rp.RowIDList.Count;
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }

        public SetCreditControlRp SetCreditControl(string pBaseJson, string pJson, int pMainCompNo) {

            Func<SUN_SUNERPDataContext, SetCreditControlRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetCreditControlRp rp = new SetCreditControlRp();
                    var result = dc.SetCreditControl(pBaseJson, pJson, pMainCompNo, 'Y', ref errCode, ref errMsg).ToList();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentCodeInList = result?.Select(r => r.AgentCodeIn).ToList();
                    rp.RecordCount = rp.AgentCodeInList.Count;
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }

        public Tuple<int, List<GetAgentCreditHistoryItemRp>> GetAgentCreditHistory(string pAgentCodeIn, string pYearMth, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetAgentCreditHistoryItemRp>>> logic =
                dc => {
                    var dbResult = dc.GetAgentCreditHistory(pAgentCodeIn, pYearMth, pPage, pPageSize).ToList();
                    var result = _autoMapper.Mapper.Map<List<GetAgentCreditHistoryResult>, List<GetAgentCreditHistoryItemRp>>(dbResult);
                    int total = 0;
                    if (result.Any()) {
                        total = dbResult[0].RecordCount ?? 0;
                    }
                    return new Tuple<int, List<GetAgentCreditHistoryItemRp>>(total, result);

                };
            return RetrieveDataFromSUNERP(logic);
        }

        public List<GetCreditControlContactPastSolutionItemRp> GetCreditControlContactPastSolution(string pAgentCodeIn, bool pIsShowAll) {
            Func<SUN_SUNERPDataContext, List<GetCreditControlContactPastSolutionItemRp>> logic =
                dc => _autoMapper.Mapper.Map<IEnumerable<GetCreditControlContactPastSolutionResult>, IEnumerable<GetCreditControlContactPastSolutionItemRp>>(dc.GetCreditControlContactPastSolution(pAgentCodeIn, pIsShowAll ? 'Y' : 'N')).ToList();
            return RetrieveDataFromSUNERP(logic);
        }

        public List<GetCreditControlContactPastResponseItemRp> GetCreditControlContactPastResponse(string pAgentCodeIn, bool pIsShowAll) {
            Func<SUN_SUNERPDataContext, List<GetCreditControlContactPastResponseItemRp>> logic =
                dc => _autoMapper.Mapper.Map<IEnumerable<GetCreditControlContactPastResponseResult>, IEnumerable<GetCreditControlContactPastResponseItemRp>>(dc.GetCreditControlContactPastResponse(pAgentCodeIn, pIsShowAll ? 'Y' : 'N')).ToList();
            return RetrieveDataFromSUNERP(logic);
        }

        public Tuple<int, List<GetCreditControlAgentDocumentItemRp>> GetCreditControlAgentDocument(string pAgentCodeIn, bool pIncludeSubsidiary, char? pStatus, char pSizeType, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetCreditControlAgentDocumentItemRp>>> logic =
                dc => {
                    var dbResult = dc.GetCreditControlAgentDocument(pAgentCodeIn, pIncludeSubsidiary ? 'Y' : 'N', pStatus, pSizeType.ToString(), pPage, pPageSize).ToList();
                    var result = _autoMapper.Mapper.Map<List<GetCreditControlAgentDocumentResult>, List<GetCreditControlAgentDocumentItemRp>>(dbResult);
                    int total = 0;
                    if (result.Any()) {
                        total = dbResult[0].RecordCount ?? 0;
                    }
                    return new Tuple<int, List<GetCreditControlAgentDocumentItemRp>>(total, result);

                };
            return RetrieveDataFromSUNERP(logic);
        }
    }
}