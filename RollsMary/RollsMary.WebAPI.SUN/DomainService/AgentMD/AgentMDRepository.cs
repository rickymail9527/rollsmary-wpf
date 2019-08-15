using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.Base;
using RollsMary.WebAPI.SUN.Global;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Xml;
using System.Xml.Linq;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.AutoMapper;

namespace RollsMary.WebAPI.SUN.DomainService.AgentMD
{
    public class AgentMDRepository : BaseRepository, IAgentMDRepository
    {
        private IAutoMapper _autoMapper;
        public AgentMDRepository(IAutoMapper pAutoMapper)
        {
            _autoMapper = pAutoMapper;
        }
        public GetEAgentMDResult RetrieveEAgentMD(string pRefNo, string pAgentCodeIn, string pAgentCName, long pTeamRid, long pUserRid, string pIDNo, string pIsAgent)
        {
            Func<SUNCRMDataContext, GetEAgentMDResult> logic = 
                dc => _autoMapper.Mapper.Map<GetEAgentMDLstResult, GetEAgentMDResult>(dc.GetEAgentMDLst(pRefNo, pAgentCodeIn, pAgentCName, pTeamRid, pUserRid, pIDNo, pIsAgent).FirstOrDefault());
            return RetrieveDataFromRollsMary(logic);
        }

        public List<GetEAgentMDCompInfoRp> RetrieveEAgentMDCompInfo(long pRefRID)
        {
            Func<SUNCRMDataContext, List<GetEAgentMDCompInfoRp>> logic = 
                dc => _autoMapper.Mapper.Map<IEnumerable<GetEAgentMDCompInfoResult>, IEnumerable<GetEAgentMDCompInfoRp>>(dc.GetEAgentMDCompInfo(pRefRID)).ToList();
            return RetrieveDataFromRollsMary(logic);
        }

        public List<GetEAgentMDOtherInfoRp> RetrieveEAgentMDOtherInfo(long pRefRID)
        {
            Func<SUNCRMDataContext, List<GetEAgentMDOtherInfoRp>> logic =
                dc => _autoMapper.Mapper.Map<IEnumerable<GetEAgentMDOtherInfoResult>, IEnumerable<GetEAgentMDOtherInfoRp>>(dc.GetEAgentMDOtherInfo(pRefRID)).ToList();
            return RetrieveDataFromRollsMary(logic);
        }

        public GetEAgentMDInfoRp RetrieveEAgentMDOtherInfo(long pRefRID, string pAgentCodeIn, string pIDNo, string pIsNew)
        {
            Func<SUNCRMDataContext, GetEAgentMDInfoRp> logic =
                dc =>dc.GetEAgentMDInfo(pRefRID, pAgentCodeIn, pIDNo, pIsNew)
                    .Select(r => new GetEAgentMDInfoRp() {RowID = r.RowID, wRefRID = r.wRefRID, wLoyaltyRating = r.wLoyaltyRating, wFundSourceRemark = r.wFundSourceRemark }).FirstOrDefault();
            return RetrieveDataFromRollsMary(logic);
        }

        public SetEAgentMDRp SetProcessEAgentMD(XElement pAgentMDXML, XElement pAgentMDInfoXML, XElement pAgentMDCompInfoXML, XElement pAgentMDOtherInfoXML, XElement pAgentMDTelXML, char pActionType, long? pUpdBy, int pMainCompNo, string pNonceToken)
        {

            Func<SUNCRMDataContext, SetEAgentMDRp> logic =
                dc =>
                {
                    int? errCode = null;
                    string errMsg = null;
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    var result = dc.SetProcessEAgentMD(pAgentMDXML, pAgentMDInfoXML, pAgentMDCompInfoXML, pAgentMDOtherInfoXML, pAgentMDTelXML, pActionType, pUpdBy, pMainCompNo, pNonceToken, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToRollsMary(logic);
        }

        public SetEAgentMDRp SetEAgentMDInfoByRefRID(long pRefRID, string pAgentCodeIn, int pMainCompNo, string pLoyaltyRating, string pFundSourceRemark, long pUpdBy)
        {

            Func<SUNCRMDataContext, SetEAgentMDRp> logic =
                dc =>
                {
                    int? errCode = null;
                    string errMsg = null;
                    SetEAgentMDRp rp = new SetEAgentMDRp();
                    var result = dc.SetEAgentMDInfoByRefRID(pRefRID, pAgentCodeIn, pMainCompNo, pLoyaltyRating, pFundSourceRemark, pUpdBy, ref errCode, ref errMsg).FirstOrDefault();
                    rp.wCode = errCode.GetValueOrDefault();
                    rp.wSuccess = !(errCode > 0);
                    rp.wMessage = errMsg;
                    rp.AgentMDResult = !rp.wSuccess ? null : new ResultDataModel { RowID = result?.RowID ?? 0 };
                    return rp;
                };
            return WriteDataToRollsMary(logic);
        }
    }
}