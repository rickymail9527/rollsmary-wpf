using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.WebAPI.SUN.DomainService.Agent {
    public class AgentService : IAgentService {
        private IAgentRepository _agentRepository;
        private IAgentMDRepository _agentMDRepository;
        private const int MAX_PREVIOUS_MONTHS = 2;
        private const string TRAN_YEARMTH_FORMAT = "yyyyMM";
        private readonly DateTime CURRENT_DATE, MAX_PREVIOUS_DATE;
        private readonly BaseInfo _documentRepository;
        private readonly DocumentRepository _ownDocRepository;
        public AgentService(IAgentRepository pAgentRepository, IAgentMDRepository pAgentMDRepository, BaseInfo pDocumentRepository, DocumentRepository pOwnDocRepository) {
            _agentRepository = pAgentRepository;
            _agentMDRepository = pAgentMDRepository;
            CURRENT_DATE = DateTime.Today;
            MAX_PREVIOUS_DATE = CURRENT_DATE.AddMonths(-MAX_PREVIOUS_MONTHS).AddDays(-CURRENT_DATE.Day + 1);
            _documentRepository = pDocumentRepository;
            _ownDocRepository = pOwnDocRepository;
        }
        public GetAgentAchievementSummary RetrieveAgentAchievementSummary(string pAgentCodeIn) {
            var dbResult = _agentRepository.RetrieveAgentAchievementSummary(pAgentCodeIn, "N", string.Empty,
                pAmtType => (string.Compare(pAmtType, AgentAchievement.ROLLING, true) == 0 || string.Compare(pAmtType, AgentAchievement.WIN_LOSS) == 0),
                CheckTranRecordsDateNotExpireMaxPreviousMonths);
            GetAgentAchievementSummary result = new GetAgentAchievementSummary();
            result.CreatedDate = dbResult.CreatedDate;
            result.TotalCreatedDays = (int)(CURRENT_DATE - result.CreatedDate).TotalDays;
            decimal? totalRollings, totalWinLosses;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.ROLLING, out totalRollings);
            result.Latest3MonthsTotalRollings = totalRollings ?? 0;
            dbResult.LatestMonthsTotal.TryGetValue(AgentAchievement.WIN_LOSS, out totalWinLosses);
            result.Latest3MonthsTotalWinLosses = totalWinLosses ?? 0;
            return result;
        }

        private bool CheckTranRecordsDateNotExpireMaxPreviousMonths(string pYearMth) {
            DateTime date;

            if (DateTime.TryParseExact(pYearMth,
                                       TRAN_YEARMTH_FORMAT,
                                       System.Globalization.CultureInfo.InvariantCulture,
                                       System.Globalization.DateTimeStyles.None,
                                       out date)) {
                if (date.Date.CompareTo(MAX_PREVIOUS_DATE) >= 0 && date.Date.CompareTo(CURRENT_DATE) <= 0)
                    return true;
            }
            return false;
        }

        public GetAgentCreditSummary RetrieveAgentCreditSummary(string pAgentCodeIn) {
            var result = _agentRepository.RetrieveAgentCreditSummary(pAgentCodeIn);
            var agentMDInfo = _agentMDRepository.RetrieveEAgentMDInfo(pAgentCodeIn, string.Empty, IsNew.N.ToString());
            if (agentMDInfo?.Result?.LoyaltyRating != null) {
                var repo = new LookupOptionRepository();
                var loyaltyRatingOptionList = repo.GenerateOptions($"|{LookupType.LOYALITYRATING_ALL}|");
                var loyaltyRating = loyaltyRatingOptionList.Where(opt => opt.Key.Equals(agentMDInfo.Result.LoyaltyRating))
                .Select(opt => opt.Desc).FirstOrDefault();
                if (result == null && loyaltyRating != null) {
                    result = new GetAgentCreditSummary();
                }
                result.LoyalityRating = loyaltyRating;
            }
            return result;
        }

        public async Task<List<long>> ManageDocuments(long pAgentRowID, List<FileInfoRt> pFileInfoList, long pUpdBy) {
            var cageCodeIn = _agentRepository.GetCageCodeInBy(ConstantString.MOBILE_DOC_MAIN_COMPNO);
            if (string.IsNullOrWhiteSpace(cageCodeIn)) {
                throw new Exception($"There is not cageCodeIn for the compNo: {ConstantString.MOBILE_DOC_MAIN_COMPNO}.");
            }
            var currentTime = DateTime.UtcNow.AddHours(8);
            List<Task<long?>> taskList = new List<Task<long?>>();
            LoginInfo.wCompMainNo = ConstantString.MOBILE_DOC_MAIN_COMPNO;
            foreach (var postedFile in pFileInfoList) {
                long rowID = postedFile.RowID;
                string type = postedFile.Type;
                string desc = postedFile.Desc;
                RecordStatus recordStatus = postedFile.RecordStatus;
                taskList.Add(Task<long?>.Factory.StartNew(() => SetDocument(pAgentRowID, string.IsNullOrWhiteSpace(postedFile.File) ? null : Convert.FromBase64String(postedFile.File), postedFile.FileName, rowID, type, desc, recordStatus, cageCodeIn, currentTime, pUpdBy)));
                Thread.Sleep(1000);//avoid same Guids when generating a new guid at the same time
            }
            return await Task.WhenAll(taskList.ToArray()).ContinueWith(rowIDs => rowIDs.Result.Where(r => r.HasValue).Select(r => r.Value).ToList());
        }

        private long? SetDocument(long pAgentRowID, byte[] pFile, string pFileName, long pRowID, string pType, string pDesc, RecordStatus pRecordStatus, string pCageCodeIn, DateTime pCurrentTime, long pUpdBy) {
            int? pErrCode = null;
            string pMsg = null;

            List<GetDocumentResult> pDocumentModel = new List<GetDocumentResult>();
            string ext = string.IsNullOrWhiteSpace(pFileName) ? string.Empty : Path.GetExtension(pFileName);

            pDocumentModel.Add(new GetDocumentResult() {
                RowID = pRowID,
                wCageCodeIn = pCageCodeIn,
                wCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO,
                wRefTable = ConstantString.AGENT_TABLE_NAME,
                wRefRID = pAgentRowID,
                wType = pType,
                wUpdDt = pCurrentTime,
                wCategory = ConstantString.DOCUMENT_CAT_AGENTMD,
                wDesc = pDesc ?? string.Empty,
                wDocExt = ext.Length > 1 ? ext.Substring(1) : ext,
                wDocName = Path.GetFileNameWithoutExtension(pFileName),
                wUpdBy = pUpdBy,
                wSysRemark = ConstantString.MOBILE_DOC_MAIN_COMPNO.ToString()
            });
            SetDocumentRt rt = new SetDocumentRt() {
                bActionType = (char)pRecordStatus,
                pDocumentModel = pDocumentModel,
                pByteFile = pRecordStatus == RecordStatus.INSERT ? pFile : null,
                bMainCompNo = ConstantString.MOBILE_DOC_MAIN_COMPNO
            };
            return _documentRepository.SetDocument(rt, ref pErrCode, ref pMsg).Select(r => r.RowID).FirstOrDefault();
        }

        public Tuple<int, List<GetDocumentByCategoryTypeRp>> RetrieveEAgentDocumentList(long pAgentRowID, string[] pTypeList, int pPage, int pPageSize) {
            return _ownDocRepository.GetDocumentByCategoryAndTypes(pAgentRowID, ConstantString.DOCUMENT_CAT_AGENTMD, $"|{string.Join("|", pTypeList == null ? CreditApplicationDocumentType.TYPE_LIST : pTypeList.Distinct().Select(type => type))}|", pPage, pPageSize);
        }


    }
}