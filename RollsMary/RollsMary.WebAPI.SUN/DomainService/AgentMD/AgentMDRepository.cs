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
                        rp.Result = dc.GetAgentMDCompInfoWithTelList(refRID).GroupBy(record => new {
                            record.RowID,
                            record.RefRID,
                            record.WorkInfo,
                            record.Position,
                            record.CompName,
                            record.IsListed,
                            record.ListedNo,
                            record.CompNationality,
                            record.CompScale,
                            record.Establishment,
                            record.CompType,
                            record.CompAsset,
                            record.HasAssetCert,
                            record.Nationality,
                            record.ProvinceCode,
                            record.CityCode,
                            record.CountyCode,
                            record.StreetAddr,
                            record.HouseAddr,
                            record.BuildingAddr,
                            record.FloorAddr,
                            record.BlockAddr,
                            record.PostCode,
                            record.NationalityName,
                            record.ProvinceCName,
                            record.CityCName,
                            record.CountyCName,
                            record.BusinessType,
                            record.BusinessCategory,
                            record.UpdBy,
                            record.UpdDt,
                            record.Tel,
                            record.CountryCode,
                            record.RecStatus,
                            record.Remark,
                            record.RegisteredFund,
                            record.UpdCName,
                            record.UpdNickName
                        }).Select(record => new GetEAgentMDCompInfoRp() {
                            RowID = record.Key.RowID,
                            WorkInfo = record.Key.WorkInfo,
                            Position = record.Key.Position,
                            CompName = record.Key.CompName,
                            IsListed = record.Key.IsListed,
                            ListedNo = record.Key.ListedNo,
                            CompNationality = record.Key.CompNationality,
                            CompScale = record.Key.CompScale,
                            Establishment = record.Key.Establishment,
                            CompType = record.Key.CompType,
                            CompAsset = record.Key.CompAsset,
                            HasAssetCert = record.Key.HasAssetCert,
                            Nationality = record.Key.Nationality,
                            ProvinceCode = record.Key.ProvinceCode,
                            CityCode = record.Key.CityCode,
                            CountyCode = record.Key.CountyCode,
                            StreetAddr = record.Key.StreetAddr,
                            HouseAddr = record.Key.HouseAddr,
                            BuildingAddr = record.Key.BuildingAddr,
                            FloorAddr = record.Key.FloorAddr,
                            BlockAddr = record.Key.BlockAddr,
                            PostCode = record.Key.PostCode,
                            NationalityName = record.Key.NationalityName,
                            ProvinceCName = record.Key.ProvinceCName,
                            CityCName = record.Key.CityCName,
                            CountyCName = record.Key.CountyCName,
                            BusinessType = record.Key.BusinessType,
                            BusinessCategory = record.Key.BusinessCategory,
                            UpdBy = record.Key.UpdBy,
                            UpdDt = record.Key.UpdDt,
                            Tel = record.Key.Tel,
                            CountryDialCode = record.Key.CountryCode,
                            RecStatus = record.Key.RecStatus,
                            Remark = record.Key.Remark,
                            RegisteredFund = record.Key.RegisteredFund ?? 0,
                            UpdCName = record.Key.UpdCName,
                            UpdNickName = record.Key.UpdNickName,
                            AgentMDTelList = record.Any(r => r.TelRowID != null) ? record.Select(r => new GetEAgentMDCompTelRp() {
                                RowID = r.TelRowID ?? 0,
                                CountryCode = r.TelCountryCode,
                                Tel = r.CompTel,
                                Seq = r.TelSeq,
                                Relation = r.TelRelation,
                                CrtBy = r.TelCrtBy ?? 0,
                                CrtByName = r.TelCrtByCName,
                                CrtDt = r.TelCrtDt,
                                UpdBy = r.TelUpdBy ?? 0,
                                UpdByName = r.TelUpdByCName,
                                UpdDt = r.TelUpdDt
                            }).OrderBy(r => r.Seq).ToList() : null
                        }).ToList();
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

        public GetEAgentMDTelListRp RetrieveEAgentMDTelList(long pRefRID, string pRecType) {
            Func<SUN_SUNERPDataContext, GetEAgentMDTelListRp> logic =
                dc => {
                    GetEAgentMDTelListRp rp = new GetEAgentMDTelListRp();
                    rp.Result = _autoMapper.Mapper.Map<IEnumerable<GetAgentMDTelResult>, IEnumerable<GetEAgentMDTelRp>>(dc.GetAgentMDTel(pRefRID, pRecType)).ToList();
                    rp.RecordCount = rp.Result.Count();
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