using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.Infos.WebApi;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.WebAPI.SUN.DataContext.SUNCRMDataContext;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.Models;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiSUNCRM;
using RollsMary.WebAPI.SUN.Models.FileDownload;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Configuration;
using System.Data.Linq;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web;
using System.Web.Http;
using System.Web.Http.Results;
using System.Xml.Linq;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Controllers.V1
{
    public class ApiAgentMDController : ApiSUNControllerBase
    {
        private IAgentMDService _agentMDService;
        public ApiAgentMDController(IAgentMDService pAgentMDService)
        {
            _agentMDService = pAgentMDService;
        }

        #region 1.0 GetAgentMDInfo
        [HttpPost]
        public IHttpActionResult GetEAgentMD(GetEAgentMDLstRt pGetEAgentMDLstRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDLstRp rp = new GetEAgentMDLstRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDLstRp> logic = pRp =>
            {
                GetEAgentMDLstRp response = (GetEAgentMDLstRp)pRp;
                response.Result = _agentMDService.RetrieveEAgentMD(pGetEAgentMDLstRt.AgentCodeIn);
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDCompInfoList([FromBody]GetEAgentMDRelatedInfoRt pEAgentMDRelatedInfoRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDCompInfoListRp rp = new GetEAgentMDCompInfoListRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDCompInfoListRp> logic = pRp =>
            {
                GetEAgentMDCompInfoListRp response = (GetEAgentMDCompInfoListRp)pRp;
                response.Result = _agentMDService.RetrieveEAgentMDCompInfo(pEAgentMDRelatedInfoRt.RefRID);
                response.RecordCount = response.Result.Count();
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDOtherInfoList([FromBody]GetEAgentMDRelatedInfoRt pEAgentMDRelatedInfoRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDOtherInfoListRp rp = new GetEAgentMDOtherInfoListRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDOtherInfoListRp> logic = pRp =>
            {
                GetEAgentMDOtherInfoListRp response = (GetEAgentMDOtherInfoListRp)pRp;
                response.Result = _agentMDService.RetrieveEAgentMDOtherInfo(pEAgentMDRelatedInfoRt.RefRID);
                response.RecordCount = response.Result.Count();
                return response;
            };
            return Json(Execute(rp, logic));
        }
        [HttpPost]
        public IHttpActionResult GetEAgentMDInfo(GetEAgentMDInfoRt pEAgentMDInfoRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            GetEAgentMDInfoListRp rp = new GetEAgentMDInfoListRp();
            Func<SUNCRMApiResponseBase, GetEAgentMDInfoListRp> logic = pRp =>
            {
                GetEAgentMDInfoListRp response = (GetEAgentMDInfoListRp)pRp;
                response.Result = _agentMDService.RetrieveEAgentMDInfo(pEAgentMDInfoRt.RefRID, pEAgentMDInfoRt.AgentCodeIn, pEAgentMDInfoRt.IDNo, pEAgentMDInfoRt.IsNew.ToString());
                return response;
            };
            return Json(Execute(rp, logic));
        }
        #endregion
        #region 1.1 SetAgentMDInfo
        [HttpPost]
        public IHttpActionResult SetEAgentMDCompInfo(SetEAgentMDCompInfoRt pEAgentMDCompInfoRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp =>
            {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDCompInfoRt.eAgentMD, pEAgentMDCompInfoRt.eAgentMDCompInfoList, null, (char)pEAgentMDCompInfoRt.eAgentMD.wRecordstatus);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDOtherInfo(SetEAgentMDOtherInfoRt pEAgentMDOtherInfoRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp =>
            {
                return _agentMDService.SetProcessEAgentMD(pEAgentMDOtherInfoRt.eAgentMD, null, pEAgentMDOtherInfoRt.eAgentMDOtherInfoList, (char)pEAgentMDOtherInfoRt.eAgentMD.wRecordstatus);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDLoyaltyRating(SetEAgentMDLoyaltyRatingRt pEAgentMDLoyaltyRatingRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp =>
            {
                return _agentMDService.SetEAgentMDInfoByRefRID(pEAgentMDLoyaltyRatingRt.wRefRID, pEAgentMDLoyaltyRatingRt.wAgentCodeIn, pEAgentMDLoyaltyRatingRt.wLoyaltyRating, null, pEAgentMDLoyaltyRatingRt.wUpdBy);
            };
            return Json(Execute(null, logic));
        }
        [HttpPost]
        public IHttpActionResult SetEAgentMDFundSource(SetEAgentMDFundSourceRemarkRt pEAgentMDFundSourceRemarkRt)
        {
            var checkResult = CheckRequestValid();
            if (checkResult != null)
                return checkResult;
            Func<SUNCRMApiResponseBase, SetEAgentMDRp> logic = pRp =>
            {
                return _agentMDService.SetEAgentMDInfoByRefRID(pEAgentMDFundSourceRemarkRt.wRefRID, pEAgentMDFundSourceRemarkRt.wAgentCodeIn, null, pEAgentMDFundSourceRemarkRt.wFundSourceRemark, pEAgentMDFundSourceRemarkRt.wUpdBy);
            };
            return Json(Execute(null, logic));
        }
        #endregion
    }
}
