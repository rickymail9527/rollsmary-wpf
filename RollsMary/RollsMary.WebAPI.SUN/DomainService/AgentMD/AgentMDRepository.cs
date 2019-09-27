using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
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
            Func<SUNCRMDataContext, GetEAgentMDResult> logic =
                dc => _autoMapper.Mapper.Map<GetEAgentMDLstResult, GetEAgentMDResult>(dc.GetEAgentMDLst(pRefNo, pAgentCodeIn, pAgentCName, pTeamRid, pUserRid, pIDNo, pIsAgent).FirstOrDefault());
            return RetrieveDataFromRollsMary(logic);
        }

        public GetEAgentMDCompInfoListRp RetrieveEAgentMDCompInfo(string pAgentCodeIn, long pUserID) {
            Func<SUNCRMDataContext, GetEAgentMDCompInfoListRp> logic =
                dc => {
                    GetEAgentMDCompInfoListRp rp = new GetEAgentMDCompInfoListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetEAgentMDCompInfoResult>, IEnumerable<GetEAgentMDCompInfoRp>>(dc.GetEAgentMDCompInfo(refRID)).ToList();
                        rp.RecordCount = rp.Result.Count();
                    }
                    return rp;
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public GetEAgentMDOtherInfoListRp RetrieveEAgentMDOtherInfo(string pAgentCodeIn, long pUserID) {
            Func<SUNCRMDataContext, GetEAgentMDOtherInfoListRp> logic =
                dc => {
                    GetEAgentMDOtherInfoListRp rp = new GetEAgentMDOtherInfoListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetEAgentMDOtherInfoResult>, IEnumerable<GetEAgentMDOtherInfoRp>>(dc.GetEAgentMDOtherInfo(refRID)).ToList();
                        rp.RecordCount = rp.Result.Count();
                    }
                    return rp;
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public GetEAgentMDInfoListRp RetrieveEAgentMDInfo(string pAgentCodeIn, string pIDNo, string pIsNew, long pUserID) {
            Func<SUNCRMDataContext, GetEAgentMDInfoListRp> logic =
                dc => {
                    GetEAgentMDInfoListRp rp = new GetEAgentMDInfoListRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    if (refRID != null) {
                        rp.Result = dc.GetEAgentMDInfo(refRID, pAgentCodeIn, pIDNo, pIsNew)
                            .Select(r => new GetEAgentMDInfoRp() { RowID = r.RowID, wLoyaltyRating = r.wLoyaltyRating }).FirstOrDefault();
                    }
                    return rp;
                };
            return RetrieveDataFromRollsMary(logic);
        }

        public SetEAgentMDRp SetProcessEAgentMD(string pAgentCodeIn, XElement pAgentMDInfoXML, XElement pAgentMDCompInfoXML, XElement pAgentMDOtherInfoXML, XElement pAgentMDTelXML, char? pActionType, long? pUpdBy, int pMainCompNo, string pNonceToken) {

            Func<SUNCRMDataContext, SetEAgentMDRp> logic =
                dc => {
                    int? errCode = null;
                    string errMsg = null;
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    var result = dc.SetProcessEAgentMD(null, pAgentMDInfoXML, pAgentMDCompInfoXML, pAgentMDOtherInfoXML, pAgentMDTelXML, pActionType, pUpdBy, pMainCompNo, pNonceToken, pAgentCodeIn, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToRollsMary(logic);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(string pAgentCodeIn, int pMainCompNo, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy) {

            Func<SUNCRMDataContext, SetEAgentMDRp> logic =
                dc => {
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    long? refRID = GetEAgentMDRowIDBy(dc, rp, pAgentCodeIn);
                    int? errCode = null;
                    string errMsg = null;
                    var result = dc.SetEAgentMDInfoByRefRID(refRID ?? 0, pAgentCodeIn, pMainCompNo, pLoyaltyRating, pFundSourceRemark, pUpdBy, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToRollsMary(logic);
        }

        private long? GetEAgentMDRowIDBy(SUNCRMDataContext dc, SUNCRMApiResponseBase rp, string pAgentCodeIn) {
            long? refRID = dc.GetEAgentMDByAgentCodeIn(pAgentCodeIn).Select(r => r.RowID).FirstOrDefault();
            rp.wSuccess = true;
            return refRID;
        }
    }
}