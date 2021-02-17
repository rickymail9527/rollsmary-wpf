using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl.Domain;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.CreditControl {
    public class CreditControlService : ICreditControlService {
        private readonly ICreditControlRepository _creditControlRepository;
        private readonly IDocumentRepository _ownDocRepository;
        private readonly IAutoMapper _autoMapper;
        public CreditControlService(ICreditControlRepository pCreditControlRepository, IDocumentRepository pOwnDocRepository, IAutoMapper pAutoMapper) {
            _creditControlRepository = pCreditControlRepository;
            _ownDocRepository = pOwnDocRepository;
            _autoMapper = pAutoMapper;
        }

        public Tuple<int, List<GetCreditControlAssetByAgentCodeInItemRp>> GetCreditControlAssetByAgentCodeIn(string pAgentCodeIn, int pPage, int pPageSize) {
            return _creditControlRepository.GetCreditControlAssetByAgentCodeIn(pAgentCodeIn, pPage, pPageSize);
        }

        public List<GetCreditControlItemRp> GetCreditControl(string pAgentCodeIn) {
            return _creditControlRepository.GetCreditControl(pAgentCodeIn);
        }

        public SetCreditControlAssetRp SetCreditControlAsset(SetCreditControlAsset[] pCreditControlAssetList, long updBy) {
            SetCreditControlAssetDomain[] assetListInDomain = null;
            if (pCreditControlAssetList.Any()) {
                assetListInDomain = _autoMapper.Mapper.Map<SetCreditControlAsset[], SetCreditControlAssetDomain[]>(pCreditControlAssetList);
                foreach (var asset in assetListInDomain) {
                    asset.UpdBy = updBy;
                }
            }
            return _creditControlRepository.SetCreditControlAsset(null, assetListInDomain != null ? JsonConvert.SerializeObject(assetListInDomain) : null, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public SetCreditControlRp SetCreditControl(SetCreditControl[] pCreditControlList, long updBy) {
            SetCreditControlDomain[] creditControlListInDomain = null;
            if (pCreditControlList.Any()) {
                creditControlListInDomain = _autoMapper.Mapper.Map<SetCreditControl[], SetCreditControlDomain[]>(pCreditControlList);
                foreach (var cc in creditControlListInDomain) {
                    cc.CrtBy = updBy;
                    cc.UpdBy = updBy;
                }
            }
            return _creditControlRepository.SetCreditControl(null, creditControlListInDomain != null ? JsonConvert.SerializeObject(creditControlListInDomain) : null, ConstantString.MOBILE_MAIN_COMPNO);
        }

        public Tuple<int, List<GetAgentCreditHistoryItemRp>> GetAgentCreditHistory(string pAgentCodeIn, string pYearMth, int pPage, int pPageSize) {
            return _creditControlRepository.GetAgentCreditHistory(pAgentCodeIn, pYearMth, pPage, pPageSize);
        }

        public List<GetCreditControlContactPastSolutionItemRp> GetCreditControlContactPastSolution(string pAgentCodeIn, bool pIsShowAll) {
            return _creditControlRepository.GetCreditControlContactPastSolution(pAgentCodeIn, pIsShowAll);
        }

        public List<GetCreditControlContactPastResponseItemRp> GetCreditControlContactPastResponse(string pAgentCodeIn, bool pIsShowAll) {
            return _creditControlRepository.GetCreditControlContactPastResponse(pAgentCodeIn, pIsShowAll);
        }

        public Tuple<int, List<GetCreditControlAgentDocumentItemRp>> GetCreditControlAgentDocument(string pAgentCodeIn, bool pIncludeSubsidiary, char? pStatus, char pSizeType, int pPage, int pPageSize) {
            return _creditControlRepository.GetCreditControlAgentDocument(pAgentCodeIn, pIncludeSubsidiary, pStatus, pSizeType, pPage, pPageSize);
        }
    }
}