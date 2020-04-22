using RollsMary.WebAPI.SUN.DataContext.SUN_SUNERPDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD {
    public class AgentMDRepository : BaseRepository, IAgentMDRepository {
        private IAutoMapper _autoMapper;
        public AgentMDRepository(IAutoMapper pAutoMapper) {
            _autoMapper = pAutoMapper;
        }
        public GetEAgentMDResult RetrieveEAgentMD(string pRefNo, string pAgentCodeIn, string pAgentCName, long pTeamRid, long pUserRid, string pIDNo, string pIsAgent) {
            Func<SUN_SUNERPDataContext, GetEAgentMDResult> logic =
                dc => _autoMapper.Mapper.Map<GetAgentMDLstResult, GetEAgentMDResult>(dc.GetAgentMDLst(pRefNo, pAgentCodeIn, pAgentCName, pTeamRid, pUserRid, pIDNo, pIsAgent).FirstOrDefault());
            return RetrieveDataFromSUNERP(logic);
        }

        public GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetEAgentMDCompInfoListRp> logic =
                dc => {
                    GetEAgentMDCompInfoListRp rp = new GetEAgentMDCompInfoListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetAgentMDCompInfoResult>, IEnumerable<GetEAgentMDCompInfoRp>>(dc.GetAgentMDCompInfo(refRID)).ToList();
                        rp.RecordCount = rp.Result.Count();
                    }
                    return rp;
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn) {
            Func<SUN_SUNERPDataContext, GetEAgentMDOtherInfoListRp> logic =
                dc => {
                    GetEAgentMDOtherInfoListRp rp = new GetEAgentMDOtherInfoListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetAgentMDOtherInfoResult>, IEnumerable<GetEAgentMDOtherInfoRp>>(dc.GetAgentMDOtherInfo(refRID)).ToList();
                        rp.RecordCount = rp.Result.Count();
                    }
                    return rp;
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIDNo, string pIsNew) {
            Func<SUN_SUNERPDataContext, GetEAgentMDInfoListRp> logic =
                dc => {
                    GetEAgentMDInfoListRp rp = new GetEAgentMDInfoListRp();
                    rp.Result = dc.GetAgentMDInfo(null, pAgentCodeIn, pIDNo, pIsNew)
                        .Select(r => new GetEAgentMDInfoRp() { RowID = r.RowID, LoyaltyRating = r.LoyaltyRating }).FirstOrDefault();
                    return rp;
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public GetEAgentMDTelListRp RetrieveEAgentMDTelList(string pAgentCodeIn, string pRecType) {
            Func<SUN_SUNERPDataContext, GetEAgentMDTelListRp> logic =
                dc => {
                    GetEAgentMDTelListRp rp = new GetEAgentMDTelListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetAgentMDTelResult>, IEnumerable<GetEAgentMDTelRp>>(dc.GetAgentMDTel(refRID, pRecType)).ToList();
                        rp.RecordCount = rp.Result.Count();
                    }
                    return rp;
                };
            return RetrieveDataFromSUNERP(logic);
        }

        public SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, XElement pAgentMDInfoXML, XElement pAgentMDCompInfoXML, XElement pAgentMDOtherInfoXML, XElement pAgentMDTelXML, char? pActionType, long? pUpdBy, int pMainCompNo, string pNonceToken) {

            Func<SUN_SUNERPDataContext, SetEAgentMDRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    var result = dc.SetProcessAgentMD(null, pAgentMDInfoXML, pAgentMDCompInfoXML, pAgentMDOtherInfoXML, pAgentMDTelXML, pActionType, pUpdBy, pMainCompNo, pNonceToken, pAgentCodeIn, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, int pMainCompNo, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy) {

            Func<SUN_SUNERPDataContext, SetEAgentMDRp> logic =
                dc => {
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    int? errCode = null;
                    string errMsg = null;
                    var result = dc.SetAgentMDInfoByRefRID(refRID ?? 0, pAgentCodeIn, pMainCompNo, pLoyaltyRating, pFundSourceRemark, pUpdBy, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToSUNERP(logic);
        }

        private long? GetEAgentMDRowIDBy(SUN_SUNERPDataContext dc, SUNCRMApiResponseBase rp, string pAgentCodeIn) {
            long? refRID = dc.GetAgentMDByAgentCodeIn(pAgentCodeIn).Select(r => r.RowID).FirstOrDefault();
            rp.wSuccess = true;
            return refRID;
        }
    }
}