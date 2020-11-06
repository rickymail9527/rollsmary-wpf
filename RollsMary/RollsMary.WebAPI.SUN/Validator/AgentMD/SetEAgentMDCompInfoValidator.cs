using FluentValidation;
using RollsMary.Share.Global.Constants;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.WebAPI.SUN.Validator.AgentMD {
    public class SetEAgentMDCompInfoValidator : AbstractValidator<SetEAgentMDCompInfo> {
        private IOptionListService _optionListService;
        private List<OptionView> _nationalityList, _provinceList, _cityList, _countyList;
        public SetEAgentMDCompInfoValidator(IOptionListService pOptionListService) {
            _optionListService = pOptionListService;
            var addressList = _optionListService.GetOptionListBy<string>(OptionListKey.ADDRESS);
            _nationalityList = addressList.Where(opt => opt.Level == ConstantString.NATIONALITY_LEVEL).ToList();
            _provinceList = addressList.Where(opt => opt.Level == ConstantString.PROVINCE_LEVEL).ToList();
            _cityList = addressList.Where(opt => opt.Level == ConstantString.CITY_LEVEL).ToList();
            _countyList = addressList.Where(opt => opt.Level == ConstantString.COUNTY_LEVEL).ToList();
            RuleFor(r => r).Must(CheckRowIDValidForUpdate).WithMessage("For recordStatus: UPDATE/DELETE, the row id must be inputted with a valid id.");
            RuleFor(r => r.WorkInfo).Must(CheckWorkInfoValid).WithMessage("The workInfo is not supported.");
            RuleFor(r => r.IsListed).Must(CheckIsListedValid).WithMessage("The isListed is not supported.");
            RuleFor(r => r.CompNationality).Must(CheckNationalityCodeValid).WithMessage("The compNationality is not supported.");
            RuleFor(r => r.CompScale).Must(CheckCompScaleValid).WithMessage("The compScale is not supported.");
            RuleFor(r => r.CompType).Must(CheckCompTypeValid).WithMessage("The compType is not supported.");
            RuleFor(r => r.CompAsset).Must(CheckCompAssetValid).WithMessage("The compAsset is not supported.");
            RuleFor(r => r.HasAssetCert).Must(CheckHasAssertCertValid).WithMessage("The hasAssertCert is not supported.");
            RuleFor(r => r.Nationality).Must(CheckNationalityCodeValid).WithMessage("The nationality is not supported.");
            RuleFor(r => r).Must(CheckProvinceCodeValid).WithMessage("The provinceCode does not exist in the compNationality.");
            RuleFor(r => r).Must(CheckCityCodeValid).WithMessage("The cityCode does not exist in the province.");
            RuleFor(r => r).Must(CheckCountyCodeValid).WithMessage("The countyCode does not exist in the city.");
            RuleFor(r => r.BusinessType).Must(CheckBusinessTypeValid).WithMessage("The businessType is not supported.");
            RuleFor(r => r.BusinessCategory).Must(CheckBusinessCategoryValid).WithMessage("The businessCategory is not supported.");
            RuleFor(r => r.CountryDialCode).Must(CheckNationalityCodeValid).WithMessage("The countryDialCode is not supported.");
            RuleFor(r => r.RecordState).Must(CheckRecordStatusKeyValid).WithMessage("The record status is not supported.");
        }

        private bool CheckRowIDValidForUpdate(SetEAgentMDCompInfo r) {
            return r.RecordState == RecordStatus.INSERT || (r.RowID > 0);
        }

        private bool CheckWorkInfoValid(string pWorkInfo) {
            return string.IsNullOrEmpty(pWorkInfo) || _optionListService.GetOptionListBy<string>(OptionListKey.EMPLOYSTATUS).Any(opt => opt.Key.Equals(pWorkInfo));
        }

        private bool CheckIsListedValid(string pIsListed) {
            return string.IsNullOrEmpty(pIsListed) || _optionListService.GetOptionListBy<string>(OptionListKey.ISLISTED).Any(opt => opt.Key.Equals(pIsListed));
        }

        private bool CheckCompScaleValid(string pCompScale) {
            return string.IsNullOrEmpty(pCompScale) || _optionListService.GetOptionListBy<string>(OptionListKey.COMPSCALE).Any(opt => opt.Key.Equals(pCompScale));
        }

        private bool CheckCompTypeValid(string pCompType) {
            return string.IsNullOrEmpty(pCompType) || _optionListService.GetOptionListBy<string>(OptionListKey.ENTERPRISETYPE).Any(opt => opt.Key.Equals(pCompType));
        }

        private bool CheckBusinessTypeValid(string pBusinessType) {
            return string.IsNullOrEmpty(pBusinessType) || _optionListService.GetOptionListBy<string>(OptionListKey.JOBTYPE).Any(opt => opt.Key.Equals(pBusinessType));
        }

        private bool CheckBusinessCategoryValid(string pBusinessCategory) {
            return string.IsNullOrEmpty(pBusinessCategory) || _optionListService.GetOptionListBy<string>(OptionListKey.JOBCATEGORY).Any(opt => opt.Key.Equals(pBusinessCategory));
        }

        private bool CheckCompAssetValid(string pCompAsset) {
            return string.IsNullOrEmpty(pCompAsset) || _optionListService.GetOptionListBy<string>(OptionListKey.TURNOVER).Any(opt => opt.Key.Equals(pCompAsset));
        }

        private bool CheckHasAssertCertValid(string pHasAssertCert) {
            return string.IsNullOrEmpty(pHasAssertCert) || _optionListService.GetOptionListBy<string>(OptionListKey.HASPROOFASSETS).Any(opt => opt.Key.Equals(pHasAssertCert));
        }

        private bool CheckNationalityCodeValid(string pNationalityCode) {
            return string.IsNullOrEmpty(pNationalityCode) || _nationalityList.Any(opt => opt.Key.Equals(pNationalityCode));
        }

        private bool CheckProvinceCodeValid(SetEAgentMDCompInfo r) {
            return string.IsNullOrEmpty(r.ProvinceCode) || _provinceList.Any(opt => opt.Key.Equals(r.ProvinceCode) && _nationalityList.Any(refOpt => refOpt.RowID == opt.RefRID && refOpt.Key.Equals(r.CompNationality)));
        }

        private bool CheckCityCodeValid(SetEAgentMDCompInfo r) {
            return string.IsNullOrEmpty(r.CityCode) || _cityList.Any(opt => opt.Key.Equals(r.CityCode) && _provinceList.Any(refOpt => refOpt.RowID == opt.RefRID && refOpt.Key.Equals(r.ProvinceCode)));
        }

        private bool CheckCountyCodeValid(SetEAgentMDCompInfo r) {
            return string.IsNullOrEmpty(r.CountyCode) || _countyList.Any(opt => opt.Key.Equals(r.CountyCode) && _cityList.Any(refOpt => refOpt.RowID == opt.RefRID && refOpt.Key.Equals(r.CityCode)));
        }

        private bool CheckRecordStatusKeyValid(RecordStatus pRecordStatus) {
            return Share.Global.Constants.General.VALID_RECORD_STATUS_LIST.Any(opt => opt == pRecordStatus);
        }
    }
}