using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.CreditApplication {
    public class CreditApplicationRepository : BaseRepository, ICreditApplicationRepository {
        private IAutoMapper _autoMapper;
        public CreditApplicationRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }
        public Tuple<bool, List<GetCreditApplicationTotalItemRp>> RetrieveCreditApplicationTotalByStatus(long pUserID, string pCreditType, string pRecStatusKeys, string pKeywords) {
            Func<SUN_SUNERPDataContext, Tuple<bool, List<GetCreditApplicationTotalItemRp>>> logic =
                dc => {
                    bool? isOnlyApproverRole = null;
                    var result = _autoMapper.Mapper.Map<IEnumerable<SUN_GetCreditApplicationTotalByStatusResult>, IEnumerable<GetCreditApplicationTotalItemRp>>(dc.SUN_GetCreditApplicationTotalByStatus(pUserID, pCreditType, pRecStatusKeys, pKeywords, ref isOnlyApproverRole)).ToList();
                    return new Tuple<bool, List<GetCreditApplicationTotalItemRp>>(isOnlyApproverRole ?? false, result);

                };
            return RetrieveDataFromSUNERP(logic);
        }

        public Tuple<int, List<GetCreditApplicationListItemRp>> RetrieveCreditApplicationListByStatus(long pUserID, string pCreditType, string pRecStatusKeys, string pKeywords, int pPage, int pPageSize) {
            Func<SUN_SUNERPDataContext, Tuple<int, List<GetCreditApplicationListItemRp>>> logic =
                dc => {
                    bool? isOnlyApproverRole = null;
                    var recordCount = dc.SUN_GetCreditApplicationTotalByStatus(pUserID, pCreditType, pRecStatusKeys, pKeywords, ref isOnlyApproverRole).Select(r => r.Total).Sum() ?? 0;
                    var result = dc.SUN_GetCreditApplicationListByStatus(pUserID, pCreditType, pRecStatusKeys, pKeywords, pPage, pPageSize).GroupBy(record => new {
                        record.RowID,
                        record.CreditTranRID,
                        record.RefNo,
                        record.CreatedBy,
                        record.CreatedByName,
                        record.RecStatus,
                        record.CreditType,
                        record.CurDateTime,
                        record.AgentCodeIn,
                        record.AgentCode_Display,
                        record.AgentCName,
                        record.AgentEName,
                        record.AgentNickName,
                        record.AgentAccountType,
                        record.AgentType,
                        record.CurrCode,
                        record.AppliedAmt,
                        record.AppliedBy,
                        record.AppliedByName,
                        record.AppliedDt
                    })
                    .Select(record => new GetCreditApplicationListItemRp() {
                        RowID = record.Key.RowID.Value,
                        CreditTranRID = record.Key.CreditTranRID,
                        RefNo = record.Key.RefNo,
                        CreatedBy = record.Key.CreatedBy.Value,
                        CreatedByName = record.Key.CreatedByName,
                        RecStatus = record.Key.RecStatus.Value,
                        CreditType = record.Key.CreditType,
                        CurDateTime = record.Key.CurDateTime.Value,
                        AgentCodeIn = record.Key.AgentCodeIn,
                        AgentCode_Display = record.Key.AgentCode_Display,
                        AgentCName = record.Key.AgentCName,
                        AgentEName = record.Key.AgentEName,
                        AgentNickName = record.Key.AgentNickName,
                        AgentAccountType = record.Key.AgentAccountType,
                        AgentType = record.Key.AgentType,
                        CurrCode = record.Key.CurrCode,
                        AppliedAmt = record.Key.AppliedAmt.Value,
                        AppliedBy = record.Key.AppliedBy,
                        AppliedByName = record.Key.AppliedByName,
                        AppliedDt = record.Key.AppliedDt,
                        AgentAccountTypeLabel = record.Select(r => new GetAgentApplicationListItemAgentLabel() { Title = r.AgentAccountTypeLabelTitle, FontColor = r.AgentAccountTypeLabelFontColor, BackgroundColor = r.AgentAccountTypeLabelBackGroundColor }).ToList(),
                        AgentTypeLabel = record.Select(r => new GetAgentApplicationListItemAgentLabel() { Title = r.AgentTypeLabelTitle, FontColor = r.AgentTypeLabelFontColor, BackgroundColor = r.AgentTypeLabelBackgroundColor }).ToList()
                    }).ToList();
                    return new Tuple<int, List<GetCreditApplicationListItemRp>>(recordCount, result);
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetCreditApplicationResultRp RetrieveCreditApplicationBy(long pRowID, long pUserID) {
            Func<SUN_SUNERPDataContext, GetCreditApplicationResultRp> logic =
                dc => _autoMapper.Mapper.Map<SUN_GetCreditApplicationResult, GetCreditApplicationResultRp>(dc.SUN_GetCreditApplication(pRowID, pUserID).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public SetCreditApplicationRp SetCreditApplication(long? rowID, long executedBy, string pAgentCodeIn, char? pRecStatus, string pCreditType, DateTime? pEffectiveDate, DateTime? pCreditExpiryDate, decimal? pAppliedAmt, string pCurrCode, string pAppliedReason, string pExaminedReason, char pActionType, bool pIsExamined, int pMainCompNo) {

            Func<SUN_SUNERPDataContext, SetCreditApplicationRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetCreditApplicationRp rp = new SetCreditApplicationRp();
                    var result = dc.SUN_SetCreditApplication(rowID, executedBy, pAgentCodeIn, pRecStatus, pCreditType, pEffectiveDate, pCreditExpiryDate, pAppliedAmt, pCurrCode, pAppliedReason, pExaminedReason, null, pActionType, pIsExamined, pMainCompNo, null, 0, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.CreditApplicationResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }
    }
}